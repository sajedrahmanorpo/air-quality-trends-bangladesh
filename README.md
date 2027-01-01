<p align="center">
  <img src="assets/logo.svg" width="160" alt="Air Quality Trends in Bangladesh logo">
</p>

<h1 align="center">Air Quality Trends in Bangladesh</h1>

<p align="center">Daily weather and air quality for all 64 districts, 2023–2025 — explored with SQLite window functions.</p>

<p align="center">English</p>

<p align="center">
  <img src="https://img.shields.io/badge/SQLite-003B57?style=flat&logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/Data-Open--Meteo-0f766e?style=flat" alt="Data: Open-Meteo">
  <img src="https://img.shields.io/badge/Status-Learning%20project-f59e0b?style=flat" alt="Status: learning project">
</p>

<p align="center">
  <a href="https://github.com/sajedrahmanorpo/air-quality-trends-bangladesh/archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download-ZIP-0f766e?style=for-the-badge" alt="Download ZIP"></a>
</p>

## About

A beginner SQL project. One row per district per day (70,144 rows) in a
single SQLite table, `daily_weather_aqi`, used to practise window
functions: `RANK`, `LAG`, running totals and 7-day moving averages —
eight questions, solved one at a time in
[`sql/02_window_function_questions.sql`](sql/02_window_function_questions.sql).

## Data source — read this first

The data comes from the **Open-Meteo** APIs (Historical Weather API and
Air Quality API): modelled / reanalysis grid values for each district's
centre coordinate, **not readings from ground sensors**. Air-quality
values were fetched hourly and averaged into daily means, so
`AQI_Level` is a daily mean of hourly US AQI, not an official daily AQI
bulletin. Full dataset notes: [`data/DATASET_README.md`](data/DATASET_README.md).

## Columns

| Column | Meaning | Unit |
|---|---|---|
| `Date` | Day of the record (`YYYY-MM-DD`) | — |
| `District` | District name, spelled as in the dataset | — |
| `Latitude` / `Longitude` | District centre coordinate | decimal degrees |
| `Avg_Temperature_C` | Daily mean temperature | °C |
| `Rainfall_mm` | Total daily rainfall | mm |
| `Max_Wind_Speed_kmh` | Maximum wind speed that day | km/h |
| `PM10` | Daily mean PM10 concentration | µg/m³ |
| `PM2.5` | Daily mean PM2.5 concentration (quote it in SQL: `"PM2.5"`) | µg/m³ |
| `AQI_Level` | Daily mean US Air Quality Index | index |

## Data quality

Every district has all 1,096 days from 2023-01-01 to 2025-12-31:
**no missing dates, no duplicates, no blank values** in any column.
Details and value ranges: [`results/data_quality_report.md`](results/data_quality_report.md),
queries in [`sql/01_data_quality.sql`](sql/01_data_quality.sql).

## How to run

```bash
python3 scripts/build_database.py   # merges data/*_2023/2024/2025.csv into air_quality.db
sqlite3 air_quality.db              # then paste queries from sql/
```

No `sqlite3` command? Open `air_quality.db` in DB Browser for SQLite
and use its Execute SQL tab.

## Findings

_To be written from the actual query results after the eight questions
are finished — nothing here is guessed in advance._

1. …
2. …
3. …

---

Made by Sajed Rahman
