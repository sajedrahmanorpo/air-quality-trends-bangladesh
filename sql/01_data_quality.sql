-- 01_data_quality.sql
-- Run against air_quality.db, table: daily_weather_aqi
-- Note: "PM2.5" needs double quotes because the column name contains a dot.

-- 1. How big is the table, and what period does it cover?
SELECT COUNT(*)                AS total_rows,
       COUNT(DISTINCT District) AS districts,
       MIN(Date)                AS first_date,
       MAX(Date)                AS last_date
FROM daily_weather_aqi;

-- 2. Rows per district (2023-2025 has 365 + 366 + 365 = 1096 days).
SELECT District, COUNT(*) AS rows_per_district,
       MIN(Date) AS first_date, MAX(Date) AS last_date
FROM daily_weather_aqi
GROUP BY District
ORDER BY rows_per_district, District;

-- 3. Missing dates: build every calendar day, then look for district-days
--    that have no matching row.
WITH RECURSIVE calendar(day) AS (
    SELECT '2023-01-01'
    UNION ALL
    SELECT date(day, '+1 day') FROM calendar WHERE day < '2025-12-31'
),
districts AS (SELECT DISTINCT District FROM daily_weather_aqi)
SELECT d.District, c.day AS missing_date
FROM districts d
CROSS JOIN calendar c
LEFT JOIN daily_weather_aqi t
       ON t.District = d.District AND t.Date = c.day
WHERE t.Date IS NULL
ORDER BY d.District, c.day;

-- 4. Duplicate district-days (should return no rows).
SELECT District, Date, COUNT(*) AS copies
FROM daily_weather_aqi
GROUP BY District, Date
HAVING COUNT(*) > 1;

-- 5. Missing (NULL) values in each column.
SELECT
    SUM(Date IS NULL)               AS missing_date,
    SUM(District IS NULL)           AS missing_district,
    SUM(Latitude IS NULL)           AS missing_latitude,
    SUM(Longitude IS NULL)          AS missing_longitude,
    SUM(Avg_Temperature_C IS NULL)  AS missing_temperature,
    SUM(Rainfall_mm IS NULL)        AS missing_rainfall,
    SUM(Max_Wind_Speed_kmh IS NULL) AS missing_wind_speed,
    SUM(PM10 IS NULL)               AS missing_pm10,
    SUM("PM2.5" IS NULL)            AS missing_pm25,
    SUM(AQI_Level IS NULL)          AS missing_aqi
FROM daily_weather_aqi;

-- 6. One fixed coordinate per district? (should return no rows)
SELECT District,
       COUNT(DISTINCT Latitude)  AS latitudes,
       COUNT(DISTINCT Longitude) AS longitudes
FROM daily_weather_aqi
GROUP BY District
HAVING latitudes > 1 OR longitudes > 1;

-- 7. Value ranges -- a quick sanity check for impossible numbers.
SELECT MIN(Avg_Temperature_C)  AS temp_min,  MAX(Avg_Temperature_C)  AS temp_max,
       MIN(Rainfall_mm)        AS rain_min,  MAX(Rainfall_mm)        AS rain_max,
       MIN(Max_Wind_Speed_kmh) AS wind_min,  MAX(Max_Wind_Speed_kmh) AS wind_max,
       MIN(PM10)               AS pm10_min,  MAX(PM10)               AS pm10_max,
       MIN("PM2.5")            AS pm25_min,  MAX("PM2.5")            AS pm25_max,
       MIN(AQI_Level)          AS aqi_min,   MAX(AQI_Level)          AS aqi_max
FROM daily_weather_aqi;
