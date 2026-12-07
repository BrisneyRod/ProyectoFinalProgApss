from __future__ import annotations

import asyncio
import sqlite3
from pathlib import Path
from typing import Any

import pytest

from mcp import Client

from marsmatch_mcp.server import LocationData, create_server


REPOSITORY_ROOT = Path(__file__).resolve().parents[2]
PACKAGED_DATABASE = REPOSITORY_ROOT / "assets" / "data" / "marsmatch.sqlite"


def _structured(result: Any) -> dict[str, Any]:
    assert result.structured_content is not None
    return result.structured_content


def test_mcp_tools_read_the_packaged_catalog_and_data() -> None:
    async def exercise_tools() -> None:
        async with Client(create_server(PACKAGED_DATABASE)) as client:
            tools = await client.list_tools()
            assert {tool.name for tool in tools.tools} == {
                "list_locations",
                "get_location_overview",
                "get_monthly_observations",
            }

            catalog = _structured(await client.call_tool("list_locations", {}))
            assert len(catalog["locations"]) == 6

            overview = _structured(
                await client.call_tool(
                    "get_location_overview", {"location_id": "atacama"}
                )
            )
            assert overview["found"] is True
            assert overview["location"]["id"] == "atacama"
            assert len(overview["location"]["variables"]) == 9
            assert overview["location"]["coverage"] == {
                "start": "2001-01-01",
                "end": "2024-12-31",
            }

            observations = _structured(
                await client.call_tool(
                    "get_monthly_observations",
                    {
                        "location_id": "atacama",
                        "variable_code": "T2M",
                        "year": 2024,
                    },
                )
            )
            assert len(observations["observations"]) == 12
            assert observations["observations"][0]["period_start"] == "2024-01-01"

    asyncio.run(exercise_tools())


def test_unknown_location_is_reported_without_running_arbitrary_sql() -> None:
    async def exercise_tool() -> None:
        async with Client(create_server(PACKAGED_DATABASE)) as client:
            result = _structured(
                await client.call_tool(
                    "get_location_overview",
                    {"location_id": "' OR 1=1 --"},
                )
            )
            assert result == {"found": False, "location_id": "' OR 1=1 --"}

    asyncio.run(exercise_tool())


def test_mcp_queries_only_validated_rows_and_keeps_missing_values(
    tmp_path: Path,
) -> None:
    database_path = tmp_path / "fixture.sqlite"
    _create_fixture(database_path)
    data = LocationData(database_path)

    overview = data.location_overview("atacama")
    assert len(overview["location"]["variables"]) == 1
    assert [source["id"] for source in overview["location"]["sources"]] == [
        "validated_source"
    ]

    observations = data.monthly_observations("atacama", "T2M", 2024)
    assert [item["period_start"] for item in observations["observations"]] == [
        "2024-01-01",
        "2024-02-01",
    ]
    assert observations["observations"][0]["value"] == 18.5
    assert observations["observations"][1]["value"] is None

    with pytest.raises(sqlite3.OperationalError):
        with data._connect() as connection:
            connection.execute("DELETE FROM locations")


def _create_fixture(path: Path) -> None:
    with sqlite3.connect(path) as connection:
        connection.executescript(
            """
            CREATE TABLE locations (
                id TEXT PRIMARY KEY, name TEXT NOT NULL, region_label TEXT NOT NULL,
                latitude REAL NOT NULL, longitude REAL NOT NULL, location_note TEXT NOT NULL
            );
            CREATE TABLE variables (
                code TEXT PRIMARY KEY, source_description TEXT NOT NULL,
                unit TEXT NOT NULL, temporal_note TEXT NOT NULL
            );
            CREATE TABLE data_sources (
                id TEXT PRIMARY KEY, provider TEXT NOT NULL, title TEXT NOT NULL,
                url TEXT NOT NULL, retrieved_at TEXT NOT NULL,
                coverage_start TEXT NOT NULL, coverage_end TEXT NOT NULL,
                original_filename TEXT NOT NULL, sha256 TEXT NOT NULL,
                validation_status TEXT NOT NULL, notes TEXT NOT NULL
            );
            CREATE TABLE observations (
                location_id TEXT NOT NULL, variable_code TEXT NOT NULL,
                source_id TEXT NOT NULL, period_start TEXT NOT NULL,
                period_end TEXT NOT NULL, value REAL,
                PRIMARY KEY (location_id, variable_code, period_start)
            );
            INSERT INTO locations VALUES
                ('atacama', 'Atacama (fixture)', 'Region de prueba', -24.5, -69.25, 'Fixture de prueba');
            INSERT INTO variables VALUES
                ('T2M', 'Temperatura de prueba', 'C', 'Media mensual');
            INSERT INTO data_sources VALUES
                ('validated_source', 'NASA POWER (fixture)', 'Fuente validada de prueba',
                 'https://example.test/validated', '2026-01-01T00:00:00Z',
                 '2024-01-01', '2024-02-29', 'fixture.csv', 'fixture',
                 'validated', 'Dato sintetico de prueba.');
            INSERT INTO data_sources VALUES
                ('rejected_source', 'NASA POWER (fixture)', 'Fuente rechazada de prueba',
                 'https://example.test/rejected', '2026-01-01T00:00:00Z',
                 '2024-01-01', '2024-03-31', 'rejected.csv', 'fixture',
                 'rejected', 'Dato sintetico rechazado de prueba.');
            INSERT INTO observations VALUES
                ('atacama', 'T2M', 'validated_source', '2024-01-01', '2024-01-31', 18.5);
            INSERT INTO observations VALUES
                ('atacama', 'T2M', 'validated_source', '2024-02-01', '2024-02-29', NULL);
            INSERT INTO observations VALUES
                ('atacama', 'T2M', 'rejected_source', '2024-03-01', '2024-03-31', 99.0);
            """
        )
