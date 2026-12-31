"""Combine the district/yearly CSVs into one CSV and one SQLite table.

Run from the project folder:  python3 scripts/build_database.py
The original column names are kept exactly as they are in the CSV files.
"""

import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RAW_DIR = ROOT / "data" / "raw"
COMBINED_CSV = ROOT / "data" / "bangladesh_daily_weather_aqi_2023_2025.csv"
DB_PATH = ROOT / "air_quality.db"

COLUMNS = ["Date", "District", "Latitude", "Longitude", "Avg_Temperature_C",
           "Rainfall_mm", "Max_Wind_Speed_kmh", "PM10", "PM2.5", "AQI_Level"]
NUMERIC = COLUMNS[2:]


def read_rows():
    # Prefer the original 64 district files; in the GitHub copy the data
    # ships as three yearly CSVs instead, which this also reads.
    sources = sorted(RAW_DIR.glob("*.csv")) or sorted(
        (ROOT / "data").glob("bangladesh_daily_weather_aqi_20??.csv"))
    rows = []
    for path in sources:
        with open(path, newline="", encoding="utf-8-sig") as f:
            reader = csv.DictReader(f)
            if reader.fieldnames != COLUMNS:
                raise ValueError(f"{path.name}: unexpected columns {reader.fieldnames}")
            rows.extend(reader)
    rows.sort(key=lambda r: (r["District"], r["Date"]))
    return rows


def main():
    rows = read_rows()

    with open(COMBINED_CSV, "w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=COLUMNS)
        writer.writeheader()
        writer.writerows(rows)

    if DB_PATH.exists():
        DB_PATH.unlink()
    con = sqlite3.connect(DB_PATH)
    con.execute("""
        CREATE TABLE daily_weather_aqi (
            "Date"               TEXT NOT NULL,
            "District"           TEXT NOT NULL,
            "Latitude"           REAL,
            "Longitude"          REAL,
            "Avg_Temperature_C"  REAL,
            "Rainfall_mm"        REAL,
            "Max_Wind_Speed_kmh" REAL,
            "PM10"               REAL,
            "PM2.5"              REAL,
            "AQI_Level"          REAL,
            PRIMARY KEY ("District", "Date")
        )
    """)
    con.executemany(
        'INSERT INTO daily_weather_aqi VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [tuple(r["Date"] if c == "Date" else r["District"] if c == "District"
               else (float(r[c]) if r[c].strip() != "" else None)
               for c in COLUMNS) for r in rows],
    )
    con.execute('CREATE INDEX idx_district_date ON daily_weather_aqi ("District", "Date")')
    con.commit()

    total, districts, first, last = con.execute(
        'SELECT COUNT(*), COUNT(DISTINCT "District"), MIN("Date"), MAX("Date") '
        'FROM daily_weather_aqi').fetchone()
    con.close()
    print(f"Rows: {total} | Districts: {districts} | Dates: {first} to {last}")
    print(f"Wrote {COMBINED_CSV.name} and {DB_PATH.name}")


if __name__ == "__main__":
    main()
