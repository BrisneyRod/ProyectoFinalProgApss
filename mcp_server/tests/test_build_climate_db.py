from __future__ import annotations

import csv
import importlib.util
import sqlite3
from pathlib import Path

import pytest

_REPOSITORY_ROOT = Path(__file__).resolve().parents[2]
_BUILDER_SPEC = importlib.util.spec_from_file_location(
    "marsmatch_climate_builder",
    _REPOSITORY_ROOT / "tools" / "build_climate_db.py",
)
assert _BUILDER_SPEC is not None and _BUILDER_SPEC.loader is not None
builder = importlib.util.module_from_spec(_BUILDER_SPEC)
_BUILDER_SPEC.loader.exec_module(builder)


_UNITS = {
    "T2M": "Temperature at 2 Meters (C)",
    "T2M_MAX": "Maximum Temperature at 2 Meters (C)",
    "T2M_MIN": "Minimum Temperature at 2 Meters (C)",
    "PRECTOTCORR": "Precipitation Corrected (mm/day)",
    "RH2M": "Relative Humidity at 2 Meters (%)",
    "ALLSKY_SFC_SW_DWN": "All Sky Shortwave Downward (kWh/m2/day)",
    "ALLSKY_SFC_UV_INDEX": "All Sky UV Index (scale)",
    "WS2M": "Wind Speed at 2 Meters (m/s)",
    "PS": "Surface Pressure (kPa)",
}
_MONTH_VALUES = {
    "T2M": "10.0",
    "T2M_MAX": "15.0",
    "T2M_MIN": "5.0",
    "PRECTOTCORR": "1.0",
    "RH2M": "50.0",
    "ALLSKY_SFC_SW_DWN": "2.5",
    "ALLSKY_SFC_UV_INDEX": "1.0",
    "WS2M": "3.2",
    "PS": "90.0",
}


def _write_synthetic_power_csv(
    path: Path,
    latitude: float,
    longitude: float,
    *,
    overrides: dict[tuple[str, str, str], str] | None = None,
) -> None:
    header = [
        "NASA/POWER Source Native Resolution",
        f"Location: Latitude {latitude} Longitude {longitude}",
        "Dates (month/day/year): 01/01/2001 through 12/31/2024 in LST",
        "Parameter(s):",
        *[
            f"{code}  {description}"
            for code, description in _UNITS.items()
        ],
        "-END HEADER-",
    ]
    overrides = overrides or {}
    with path.open("w", encoding="utf-8", newline="") as stream:
        stream.write("\n".join(header) + "\n")
        writer = csv.writer(stream)
        writer.writerow(["PARAMETER", "YEAR", *builder.MONTHS, "ANN"])
        for code in builder.PARAMETERS:
            for year in range(2001, 2025):
                month_values = [
                    overrides.get((code, str(year), month), _MONTH_VALUES[code])
                    for month in builder.MONTHS
                ]
                annual = _MONTH_VALUES[code]
                writer.writerow([code, year, *month_values, annual])


def test_validate_dataset_accepts_complete_synthetic_power_file(
    tmp_path: Path,
) -> None:
    path = tmp_path / "synthetic_power.csv"
    _write_synthetic_power_csv(path, -24.5, -69.25)

    header_lines, rows, header = builder.validate_dataset(path, -24.5, -69.25)

    assert len(rows) == 216
    assert builder.parse_coordinates(
        builder.extract_header_value(header_lines, "Location:")
    ) == (-24.5, -69.25)
    assert "-END HEADER-" not in header
    assert builder.parse_parameter_metadata(header_lines)["PRECTOTCORR"] == (
        "Precipitation Corrected (mm/day)",
        "mm/day",
    )


def test_validate_dataset_rejects_coordinate_mismatch(tmp_path: Path) -> None:
    path = tmp_path / "synthetic_power.csv"
    _write_synthetic_power_csv(path, -24.0, -69.25)

    with pytest.raises(ValueError, match="Coordinate mismatch"):
        builder.validate_dataset(path, -24.5, -69.25)


def test_validate_dataset_rejects_values_outside_screening_range(
    tmp_path: Path,
) -> None:
    path = tmp_path / "synthetic_power.csv"
    _write_synthetic_power_csv(
        path,
        -24.5,
        -69.25,
        overrides={("RH2M", "2001", "JAN"): "101.0"},
    )

    with pytest.raises(ValueError, match="outside broad screening range"):
        builder.validate_dataset(path, -24.5, -69.25)


def test_build_creates_monthly_sqlite_and_preserves_missing_values(
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    raw_dir = tmp_path / "data" / "raw" / "nasa_power"
    output = tmp_path / "data" / "processed" / "marsmatch.sqlite"
    raw_dir.mkdir(parents=True)
    for dataset in builder.DATASETS:
        location_id, _name, _region, latitude, longitude, filename, _note = dataset
        overrides = (
            {("T2M", "2001", "JAN"): "-999"}
            if location_id == "atacama"
            else None
        )
        _write_synthetic_power_csv(
            raw_dir / filename,
            latitude,
            longitude,
            overrides=overrides,
        )

    monkeypatch.setattr(builder, "ROOT", tmp_path)
    monkeypatch.setattr(builder, "RAW_DIR", raw_dir)
    monkeypatch.setattr(builder, "OUTPUT", output)

    builder.build()

    assert output.is_file()
    assert not output.with_name(output.name + ".tmp").exists()
    with sqlite3.connect(output) as connection:
        assert connection.execute("SELECT COUNT(*) FROM locations").fetchone()[0] == 6
        assert connection.execute("SELECT COUNT(*) FROM variables").fetchone()[0] == 9
        assert connection.execute("SELECT COUNT(*) FROM data_sources").fetchone()[0] == 6
        assert connection.execute("SELECT COUNT(*) FROM observations").fetchone()[0] == 15_552
        assert connection.execute(
            "SELECT COUNT(*) FROM observations WHERE value IS NULL"
        ).fetchone()[0] == 1
        assert connection.execute(
            """
            SELECT period_start, period_end, value
            FROM observations
            WHERE location_id = 'atacama' AND variable_code = 'T2M'
              AND period_start = '2001-01-01'
            """
        ).fetchone() == ("2001-01-01", "2001-01-31", None)
        assert connection.execute(
            """
            SELECT period_end FROM observations
            WHERE location_id = 'atacama' AND variable_code = 'T2M'
              AND period_start = '2004-02-01'
            """
        ).fetchone()[0] == "2004-02-29"
        assert connection.execute(
            "SELECT COUNT(*) FROM data_sources WHERE validation_status != 'validated'"
        ).fetchone()[0] == 0
