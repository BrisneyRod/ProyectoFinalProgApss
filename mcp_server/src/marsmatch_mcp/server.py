"""Read-only MCP tools for the packaged MarsMatch SQLite dataset."""

from __future__ import annotations

import os
import sqlite3
from pathlib import Path
from typing import Annotated, Any

from mcp.server import MCPServer
from mcp.types import ToolAnnotations
from pydantic import Field


_REPOSITORY_ROOT = Path(__file__).resolve().parents[3]
_DEFAULT_DATABASE_PATH = _REPOSITORY_ROOT / "assets" / "data" / "marsmatch.sqlite"
_VALIDATION_STATUS = "validated"


def _database_path(path: Path | str | None = None) -> Path:
    configured_path = path or os.environ.get("MARSMATCH_DB_PATH")
    selected_path = Path(configured_path) if configured_path else _DEFAULT_DATABASE_PATH
    try:
        return selected_path.expanduser().resolve(strict=True)
    except OSError as error:
        raise RuntimeError(
            "No se encontro la base SQLite. Configura MARSMATCH_DB_PATH o revisa el asset del proyecto."
        ) from error


class LocationData:
    """Small read-only query layer used by the MCP tools."""

    def __init__(self, database_path: Path | str | None = None) -> None:
        self.database_path = _database_path(database_path)

    def _connect(self) -> sqlite3.Connection:
        uri = f"{self.database_path.as_uri()}?mode=ro"
        try:
            connection = sqlite3.connect(uri, uri=True, timeout=2)
        except sqlite3.Error as error:
            raise RuntimeError("No se pudo abrir la base SQLite local en modo lectura.") from error
        connection.row_factory = sqlite3.Row
        connection.execute("PRAGMA query_only = ON")
        connection.execute("PRAGMA busy_timeout = 2000")
        return connection

    def list_locations(self) -> dict[str, Any]:
        with self._connect() as connection:
            rows = connection.execute(
                """
                SELECT id, name, region_label
                FROM locations
                ORDER BY name COLLATE NOCASE
                """
            ).fetchall()
        return {"locations": [dict(row) for row in rows]}

    def location_overview(self, location_id: str) -> dict[str, Any]:
        location_id = _checked_text(location_id, "location_id", 64)
        with self._connect() as connection:
            location = connection.execute(
                """
                SELECT id, name, region_label, latitude, longitude, location_note
                FROM locations
                WHERE id = ?
                """,
                (location_id,),
            ).fetchone()
            if location is None:
                return {"found": False, "location_id": location_id}

            variables = connection.execute(
                """
                SELECT
                    v.code,
                    v.source_description AS display_name,
                    v.unit,
                    v.temporal_note AS temporal_description,
                    o.source_id,
                    COUNT(o.period_start) AS observation_count,
                    MIN(o.period_start) AS first_period,
                    MAX(o.period_end) AS last_period
                FROM observations o
                JOIN variables v ON v.code = o.variable_code
                JOIN data_sources s ON s.id = o.source_id
                WHERE o.location_id = ? AND s.validation_status = ?
                GROUP BY v.code, v.source_description, v.unit, v.temporal_note, o.source_id
                ORDER BY v.code
                """,
                (location_id, _VALIDATION_STATUS),
            ).fetchall()
            sources = connection.execute(
                """
                SELECT DISTINCT
                    s.id, s.provider, s.title, s.url, s.retrieved_at,
                    s.coverage_start, s.coverage_end, s.notes, s.validation_status
                FROM data_sources s
                JOIN observations o ON o.source_id = s.id
                WHERE o.location_id = ? AND s.validation_status = ?
                ORDER BY s.id
                """,
                (location_id, _VALIDATION_STATUS),
            ).fetchall()

        source_ranges = [
            (source["coverage_start"], source["coverage_end"])
            for source in sources
            if source["coverage_start"] and source["coverage_end"]
        ]
        overview = dict(location)
        overview["variables"] = [dict(row) for row in variables]
        overview["sources"] = [dict(row) for row in sources]
        overview["coverage"] = (
            {
                "start": min(start for start, _ in source_ranges),
                "end": max(end for _, end in source_ranges),
            }
            if source_ranges
            else None
        )
        overview["limitations"] = [
            location["location_note"],
            "NASA POWER es un producto de grilla/modelo, no una estacion local.",
        ]
        return {"found": True, "location": overview}

    def monthly_observations(
        self,
        location_id: str,
        variable_code: str,
        year: int,
    ) -> dict[str, Any]:
        location_id = _checked_text(location_id, "location_id", 64)
        variable_code = _checked_text(variable_code, "variable_code", 48)
        with self._connect() as connection:
            location = connection.execute(
                "SELECT id, name FROM locations WHERE id = ?", (location_id,)
            ).fetchone()
            if location is None:
                return {"found": False, "location_id": location_id}

            rows = connection.execute(
                """
                SELECT
                    o.location_id,
                    o.variable_code,
                    v.source_description AS display_name,
                    v.unit,
                    v.temporal_note AS temporal_description,
                    o.source_id,
                    o.period_start,
                    o.period_end,
                    o.value
                FROM observations o
                JOIN variables v ON v.code = o.variable_code
                JOIN data_sources s ON s.id = o.source_id
                WHERE o.location_id = ?
                  AND o.variable_code = ?
                  AND o.period_start >= ?
                  AND o.period_start < ?
                  AND s.validation_status = ?
                ORDER BY o.period_start
                """,
                (
                    location_id,
                    variable_code,
                    f"{year:04d}-01-01",
                    f"{year + 1:04d}-01-01",
                    _VALIDATION_STATUS,
                ),
            ).fetchall()

        return {
            "found": True,
            "location": dict(location),
            "variable_code": variable_code,
            "year": year,
            "observations": [dict(row) for row in rows],
            "note": "Los valores faltantes permanecen como null; no se reemplazan por cero.",
        }


def _checked_text(value: str, field_name: str, max_length: int) -> str:
    normalized = value.strip()
    if not normalized or len(normalized) > max_length:
        raise ValueError(f"{field_name} debe contener entre 1 y {max_length} caracteres.")
    return normalized


def create_server(database_path: Path | str | None = None) -> MCPServer:
    """Create a server bound to a packaged or explicitly configured SQLite file."""

    data = LocationData(database_path)
    server = MCPServer(
        "MarsMatch SQLite",
        version="0.1.0",
        instructions=(
            "Consulta unicamente datos NASA POWER marcados como validated en la SQLite local. "
            "Los resultados son estimaciones de grilla/modelo, no mediciones locales ni una comparacion con Marte."
        ),
    )
    read_only_catalog = ToolAnnotations(read_only_hint=True, open_world_hint=False)

    @server.tool(title="Listar ubicaciones", annotations=read_only_catalog)
    def list_locations() -> dict[str, Any]:
        """Lista las seis ubicaciones disponibles en el catalogo local."""
        return data.list_locations()

    @server.tool(title="Consultar ficha ambiental", annotations=read_only_catalog)
    def get_location_overview(location_id: str) -> dict[str, Any]:
        """Devuelve coordenadas, variables, cobertura, fuente y limites de un lugar."""
        return data.location_overview(location_id)

    @server.tool(title="Consultar observaciones mensuales", annotations=read_only_catalog)
    def get_monthly_observations(
        location_id: str,
        variable_code: str,
        year: Annotated[int, Field(ge=2001, le=2024)],
    ) -> dict[str, Any]:
        """Devuelve hasta doce observaciones mensuales validadas de una variable y ano."""
        return data.monthly_observations(location_id, variable_code, year)

    return server


mcp = create_server()


if __name__ == "__main__":
    mcp.run(transport="stdio")
