# Data quality report

Checked 2026-12-31 against `air_quality.db` (table `daily_weather_aqi`),
built from the 64 CSV files in `Bangladesh_64Districts_weather_Data.zip`.
Queries: `sql/01_data_quality.sql`.

| Check | Result |
|---|---|
| CSV files | 64, all with the identical 10-column header |
| Total rows | 70,144 |
| Districts | 64 |
| Date range | 2023-01-01 to 2025-12-31 |
| Rows per district | 1,096 for every district (365 + 366 + 365 days) |
| Missing district-dates | 0 |
| Duplicate district-dates | 0 |
| Blank/NULL values | 0 in every column |
| Coordinate changes within a district | none — one latitude/longitude per district |
| Negative rainfall / wind / PM / AQI | 0 rows |
| Rows where PM2.5 > PM10 | 0 |

## Value ranges

| Column | Min | Max | Mean |
|---|---:|---:|---:|
| Avg_Temperature_C | 12.5 | 36.5 | 25.31 |
| Rainfall_mm | 0.0 | 713.1 | 5.60 |
| Max_Wind_Speed_kmh | 3.1 | 63.9 | 13.46 |
| PM10 (µg/m³) | 1.42 | 450.25 | 58.23 |
| PM2.5 (µg/m³) | 1.14 | 314.88 | 43.91 |
| AQI_Level (daily mean US AQI) | 11.88 | 394.50 | 109.65 |

## One value to treat with care

The largest rainfall value is **713.1 mm in Sherpur on 2024-10-04**
(next highest: 382.0 mm in CoxBazar on 2024-09-13). It is kept as-is —
nothing was deleted — but it is an extreme modelled value, so any
rainfall finding that depends on it should say so.

District names are kept exactly as spelled in the dataset
(e.g. Barisal, Bogra, Chittagong, Comilla, CoxBazar, Jessore,
Nawabganj, Sirajgonj).
