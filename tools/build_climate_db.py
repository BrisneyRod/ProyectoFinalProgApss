"""Build the MarsMatch source SQLite database from NASA POWER CSVs.

Run from any directory with: python tools/build_climate_db.py
The generated database is data/processed/marsmatch.sqlite. Copy it to
assets/data/marsmatch.sqlite to update the packaged Flutter seed.
"""

from __future__ import annotations

import csv
import hashlib
import re
import sqlite3
from calendar import monthrange
from datetime import date
from pathlib import Path
from urllib.parse import urlencode


ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw" / "nasa_power"
OUTPUT = ROOT / "data" / "processed" / "marsmatch.sqlite"
RETRIEVED_AT = "2026-12-01"
PARAMETERS = (
    "T2M",
    "T2M_MAX",
    "T2M_MIN",
    "PRECTOTCORR",
    "RH2M",
    "ALLSKY_SFC_SW_DWN",
    "ALLSKY_SFC_UV_INDEX",
    "WS2M",
    "PS",
)
MONTHS = (
    "JAN", "FEB", "MAR", "APR", "MAY", "JUN",
    "JUL", "AUG", "SEP", "OCT", "NOV", "DEC",
)
MISSING_SENTINELS = {"-999", "-999.0", ""}

DATASETS = (
    ("atacama", "Desierto de Atacama", "Chile", -24.5, -69.25,
     "Atacama_Chile_mensual_2001-2024.csv",
     "Punto indicado por el material del curso; no se afirma que sea Yungay."),
    ("galapagos_sierra_negra", "Sierra Negra", "Galápagos, Ecuador", -0.83, -91.17,
     "Galapagos_Sierra_Negra_lava_mensual_2001-2024.csv",
     "Punto representativo de la zona según el curso; no es una estación sobre una colada específica."),
    ("chimborazo_arenal", "Arenal del Chimborazo", "Ecuador", -1.47, -78.82,
     "Chimborazo_arenal_Ecuador_mensual_2001-2024.csv",
     "Etiqueta y punto del material del curso; no se adjudica al Gran Arenal sin confirmación independiente."),
    ("death_valley", "Valle de la Muerte", "Estados Unidos", 36.46, -116.87,
     "Valle_de_la_Muerte_EEUU_mensual_2001-2024.csv",
     "Punto indicado por el curso; no se afirma que corresponda a Badwater Basin."),
    ("haughton_crater", "Cráter Haughton", "Canadá", 75.38, -89.68,
     "Crater_Haughton_Canada_mensual_2001-2024.csv",
     "Punto representativo del entorno del cráter según el curso."),
    ("mcmurdo_dry_valleys", "Valles Secos de McMurdo", "Antártida", -77.5, 162.0,
     "Valles_Secos_McMurdo_Antartida_mensual_2001-2024.csv",
     "Punto indicado por el curso; no representa por sí solo toda la región."),
)

TEMPORAL_NOTES = {
    "T2M": "Valor mensual de temperatura a 2 m; revisar agregación POWER para el uso concreto.",
    "T2M_MAX": "Extremo máximo según POWER; no equivale a la media mensual de máximas diarias (T2M_MAX_AVG).",
    "T2M_MIN": "Extremo mínimo según POWER; no etiquetar como media mensual.",
    "PRECTOTCORR": "Tasa media mensual reportada en mm/day; no es el total mensual acumulado.",
    "RH2M": "Valor mensual de humedad relativa a 2 m; unidad porcentual.",
    "ALLSKY_SFC_SW_DWN": "Irradiancia media diaria agregada al periodo mensual; unidad kWh/m²/day.",
    "ALLSKY_SFC_UV_INDEX": "Índice UV medio del periodo según POWER; conservar la unidad/escala reportada, no interpretarlo como dosis acumulada.",
    "WS2M": "Valor mensual de velocidad de viento a 2 m; revisar agregación POWER para el uso concreto.",
    "PS": "Valor mensual de presión superficial; revisar agregación POWER para el uso concreto.",
}

# Broad plausibility screens for Earth-scale data, not scientific acceptance limits.
PLAUSIBILITY_RANGES = {
    "T2M": (-100.0, 70.0),
    "T2M_MAX": (-100.0, 70.0),
    "T2M_MIN": (-100.0, 70.0),
    "PRECTOTCORR": (0.0, 1500.0),
    "RH2M": (0.0, 100.0),
    "ALLSKY_SFC_SW_DWN": (0.0, 40.0),
    "ALLSKY_SFC_UV_INDEX": (0.0, 30.0),
    "WS2M": (0.0, 100.0),
    "PS": (0.0, 120.0),
}


SCHEMA = """
PRAGMA foreign_keys = ON;
CREATE TABLE locations (
    id TEXT PRIMARY KEY,
    name TEXT NOT NULL,
    region_label TEXT NOT NULL,
    latitude REAL NOT NULL,
    longitude REAL NOT NULL,
    location_note TEXT NOT NULL
);
CREATE TABLE variables (
    code TEXT PRIMARY KEY,
    source_description TEXT NOT NULL,
    unit TEXT NOT NULL,
    temporal_note TEXT NOT NULL
);
CREATE TABLE data_sources (
    id TEXT PRIMARY KEY,
    provider TEXT NOT NULL,
    title TEXT NOT NULL,
    url TEXT NOT NULL,
    retrieved_at TEXT NOT NULL,
    coverage_start TEXT NOT NULL,
    coverage_end TEXT NOT NULL,
    original_filename TEXT NOT NULL,
    sha256 TEXT NOT NULL,
    validation_status TEXT NOT NULL CHECK (validation_status IN ('pending','validated','rejected')),
    notes TEXT NOT NULL
);
CREATE TABLE observations (
    location_id TEXT NOT NULL REFERENCES locations(id),
    variable_code TEXT NOT NULL REFERENCES variables(code),
    source_id TEXT NOT NULL REFERENCES data_sources(id),
    period_start TEXT NOT NULL,
    period_end TEXT NOT NULL,
    value REAL,
    PRIMARY KEY (location_id, variable_code, period_start)
);
CREATE INDEX idx_observations_location_period
    ON observations(location_id, period_start, variable_code);
"""


def read_power_csv(path: Path) -> tuple[list[str], list[dict[str, str]], str]:
    text = path.read_text(encoding="utf-8-sig")
    lines = text.splitlines()
    try:
        end_header = lines.index("-END HEADER-")
    except ValueError as exc:
        raise ValueError(f"NASA POWER header terminator missing: {path.name}") from exc
    header = "\n".join(lines[:end_header])
    rows = list(csv.DictReader(lines[end_header + 1 :]))
    if not rows or set(rows[0]) != {"PARAMETER", "YEAR", *MONTHS, "ANN"}:
        raise ValueError(f"Unexpected CSV columns: {path.name}")
    return lines[:end_header], rows, header


def extract_header_value(lines: list[str], prefix: str) -> str:
    return next((line[len(prefix):].strip() for line in lines if line.startswith(prefix)), "")


def parse_coordinates(location_line: str) -> tuple[float, float]:
    match = re.search(r"Latitude\s+(-?\d+(?:\.\d+)?)\s+Longitude\s+(-?\d+(?:\.\d+)?)", location_line)
    if not match:
        raise ValueError(f"Could not parse NASA POWER location header: {location_line}")
    return float(match.group(1)), float(match.group(2))


def parse_parameter_metadata(lines: list[str]) -> dict[str, tuple[str, str]]:
    result: dict[str, tuple[str, str]] = {}
    in_parameters = False
    for line in lines:
        if line.startswith("Parameter(s):"):
            in_parameters = True
            continue
        if in_parameters:
            match = re.match(r"^\s*([A-Z0-9_]+)\s{2,}(.+?)\s*$", line)
            if match:
                label = match.group(2)
                unit_match = re.search(r"\(([^()]*(?:%|/|m|Pa|C)[^()]*)\)\s*$", label)
                unit = unit_match.group(1) if unit_match else "as reported by NASA POWER"
                result[match.group(1)] = (label, unit)
    return result


def source_url(latitude: float, longitude: float) -> str:
    query = urlencode({
        "parameters": ",".join(PARAMETERS),
        "community": "RE",
        "longitude": longitude,
        "latitude": latitude,
        "start": 2001,
        "end": 2024,
        "format": "CSV",
    })
    return f"https://power.larc.nasa.gov/api/temporal/monthly/point?{query}"


def validate_dataset(path: Path, latitude: float, longitude: float) -> tuple[list[str], list[dict[str, str]], str]:
    header_lines, rows, header = read_power_csv(path)
    reported_lat, reported_lon = parse_coordinates(extract_header_value(header_lines, "Location:"))
    if (reported_lat, reported_lon) != (latitude, longitude):
        raise ValueError(f"Coordinate mismatch in {path.name}: {(reported_lat, reported_lon)}")
    if extract_header_value(header_lines, "Dates (month/day/year):") != "01/01/2001 through 12/31/2024 in LST":
        raise ValueError(f"Unexpected coverage in {path.name}")
    counts = {code: 0 for code in PARAMETERS}
    seen: set[tuple[str, str]] = set()
    by_year: dict[str, dict[str, dict[str, str]]] = {}
    for row in rows:
        code, year = row["PARAMETER"], row["YEAR"]
        if code not in counts:
            raise ValueError(f"Unexpected parameter {code} in {path.name}")
        key = (code, year)
        if key in seen:
            raise ValueError(f"Duplicate parameter/year {key} in {path.name}")
        seen.add(key)
        counts[code] += 1
        by_year.setdefault(year, {})[code] = row
        for month in MONTHS + ("ANN",):
            value = row[month]
            if value in MISSING_SENTINELS:
                continue
            numeric = float(value)
            if numeric != numeric or numeric in (float("inf"), float("-inf")):
                raise ValueError(f"Non-finite value in {path.name}: {key}, {month}")
            low, high = PLAUSIBILITY_RANGES[code]
            if not low <= numeric <= high:
                raise ValueError(f"Value outside broad screening range in {path.name}: {key}, {month}={numeric}")
    if len(rows) != 216 or any(count != 24 for count in counts.values()):
        raise ValueError(f"Incomplete 2001–2024 coverage in {path.name}: {counts}")
    for year, parameters in by_year.items():
        if set(parameters) != set(PARAMETERS):
            raise ValueError(f"Missing parameter for {year} in {path.name}")
        for month in MONTHS + ("ANN",):
            minimum = parameters["T2M_MIN"][month]
            mean = parameters["T2M"][month]
            maximum = parameters["T2M_MAX"][month]
            if any(value in MISSING_SENTINELS for value in (minimum, mean, maximum)):
                continue
            if not float(minimum) <= float(mean) <= float(maximum):
                raise ValueError(f"T2M_MIN <= T2M <= T2M_MAX violated in {path.name}, {year}-{month}")
    return header_lines, rows, header


def build() -> None:
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temporary_output = OUTPUT.with_name(OUTPUT.name + ".tmp")
    if temporary_output.exists():
        temporary_output.unlink()

    connection = sqlite3.connect(temporary_output)
    try:
        connection.executescript(SCHEMA)
        known_metadata: dict[str, tuple[str, str]] = {}
        for location_id, name, region, latitude, longitude, filename, location_note in DATASETS:
            path = RAW_DIR / filename
            header_lines, rows, _ = validate_dataset(path, latitude, longitude)
            metadata = parse_parameter_metadata(header_lines)
            connection.execute(
                "INSERT INTO locations VALUES (?, ?, ?, ?, ?, ?)",
                (location_id, name, region, latitude, longitude, location_note),
            )

            source_id = f"nasa_power_{location_id}_2001_2024"
            source_notes = (
                "Monthly NASA POWER response retained as raw CSV. "
                "Point coordinate is from the course dataset; source grid/model is not a local station. "
                "Structural, metadata, missing-value and broad plausibility checks passed. "
                "Location-specific representativeness is documented separately. "
                "ANN values are intentionally not imported into monthly observations."
            )
            connection.execute(
                "INSERT INTO data_sources VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                (
                    source_id, "NASA POWER", "Monthly and Annual Point API", source_url(latitude, longitude),
                    RETRIEVED_AT, "2001-01-01", "2024-12-31", filename,
                    hashlib.sha256(path.read_bytes()).hexdigest(), "validated", source_notes,
                ),
            )

            for code, (description, unit) in metadata.items():
                if code in known_metadata and known_metadata[code] != (description, unit):
                    raise ValueError(f"Inconsistent metadata for {code} in {filename}")
                known_metadata[code] = (description, unit)
                connection.execute(
                    "INSERT OR IGNORE INTO variables VALUES (?, ?, ?, ?)",
                    (code, description, unit, TEMPORAL_NOTES[code]),
                )

            for row in rows:
                code = row["PARAMETER"]
                year = int(row["YEAR"])
                for month_number, month in enumerate(MONTHS, start=1):
                    raw_value = row[month]
                    value = None if raw_value in MISSING_SENTINELS else float(raw_value)
                    last_day = monthrange(year, month_number)[1]
                    connection.execute(
                        "INSERT INTO observations VALUES (?, ?, ?, ?, ?, ?)",
                        (
                            location_id, code, source_id,
                            date(year, month_number, 1).isoformat(),
                            date(year, month_number, last_day).isoformat(), value,
                        ),
                    )
        connection.commit()
    finally:
        connection.close()
    temporary_output.replace(OUTPUT)


if __name__ == "__main__":
    build()
    print(f"SQLite staging database created: {OUTPUT.relative_to(ROOT)}")
