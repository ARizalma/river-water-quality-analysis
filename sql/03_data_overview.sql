-- ==========================================
-- A. GENERAL DATA OVERVIEW
-- ==========================================

/*USE water_quality_db;

-- A.1 Dataset Summary

SELECT
    COUNT(*) AS total_measurements,
    COUNT(DISTINCT river_name) AS total_rivers,
    COUNT(DISTINCT sampling_point) AS total_sampling_points,
    COUNT(DISTINCT parameter_name) AS total_parameters,
    COUNT(DISTINCT parameter_category) AS total_categories,
    COUNT(DISTINCT sampling_month) AS total_sampling_months,
    COUNT(DISTINCT monitoring_period) AS total_monitoring_periods
FROM water_quality;

-- A.2 Sampling Point Validation

SELECT
    sampling_point,
    COUNT(DISTINCT river_name) AS total_rivers
FROM water_quality
GROUP BY sampling_point

-- A.3 Monitoring Period Overview

SELECT
    year,
    monitoring_period,
    sampling_month,
    COUNT(*) AS total_measurements,
    COUNT(DISTINCT river_name) AS total_rivers,
    COUNT(DISTINCT sampling_point) AS total_sampling_points,
    COUNT(DISTINCT parameter_name) AS total_parameters
FROM water_quality
GROUP BY
    year,
    monitoring_period,
    sampling_month
ORDER BY
    year,
    sampling_month;
    
-- A.4 Parameter Category Overview

SELECT
    parameter_category,
    COUNT(DISTINCT parameter_name) AS total_parameters,
    COUNT(*) AS total_measurements,
    COUNT(DISTINCT river_name) AS total_rivers,
    COUNT(DISTINCT sampling_point) AS total_sampling_points
FROM water_quality
GROUP BY parameter_category
ORDER BY total_measurements DESC;

-- A.5 Data Completeness

-- A.5.1 Null Value Check

SELECT
    COUNT(*) - COUNT(sampling_point) AS null_sampling_point,
    COUNT(*) - COUNT(latitude) AS null_latitude,
    COUNT(*) - COUNT(longitude) AS null_longitude,
    COUNT(*) - COUNT(parameter_category) AS null_category,
    COUNT(*) - COUNT(parameter_name) AS null_parameter,
    COUNT(*) - COUNT(water_quality_standard) AS null_standard,
    COUNT(*) - COUNT(measurement_value) AS null_measurement,
    COUNT(*) - COUNT(year) AS null_year,
    COUNT(*) - COUNT(monitoring_period) AS null_period,
    COUNT(*) - COUNT(sampling_month) AS null_month,
    COUNT(*) - COUNT(river_name) AS null_river,
    COUNT(*) - COUNT(location) AS null_location
FROM water_quality;

-- A.5.2 Duplicate Measurement Check

SELECT
    year,
    river_name,
    sampling_point,
    monitoring_period,
    sampling_month,
    parameter_name,
    COUNT(*) AS record_count
FROM water_quality
GROUP BY
    year,
    river_name,
    sampling_point,
    monitoring_period,
    sampling_month,
    parameter_name
HAVING COUNT(*) > 1
ORDER BY record_count DESC;

-- A.5.2.1 Duplicate Investigation

SELECT
    river_name,
    sampling_point,
    latitude,
    longitude,
    location,
    parameter_name,
    measurement_value,
    water_quality_standard
FROM water_quality
WHERE sampling_point = 'TRB-3'
    AND sampling_month = 5
    AND parameter_name = 'pH'
ORDER BY
    latitude,
    longitude,
    measurement_value;*/
    
USE water_quality_db;

CREATE TABLE water_quality_new LIKE water_quality;

ALTER TABLE water_quality_new
ADD COLUMN is_repeated_measurement BOOLEAN;

TRUNCATE TABLE water_quality_new;

ALTER TABLE water_quality_new
MODIFY COLUMN is_repeated_measurement VARCHAR(5);

SELECT
    is_repeated_measurement,
    COUNT(*) AS total_records
FROM water_quality_new
GROUP BY is_repeated_measurement;

SET SESSION SQL_SAFE_UPDATES = 0;

UPDATE water_quality_new
SET is_repeated_measurement = CASE
    WHEN is_repeated_measurement = 'True' THEN '1'
    WHEN is_repeated_measurement = 'False' THEN '0'
    ELSE NULL
END;

SET SESSION SQL_SAFE_UPDATES = 1;

ALTER TABLE water_quality_new
MODIFY COLUMN is_repeated_measurement BOOLEAN;

SELECT
    is_repeated_measurement,
    COUNT(*) AS total_records
FROM water_quality_new
GROUP BY is_repeated_measurement;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT river_name) AS total_rivers,
    COUNT(DISTINCT sampling_point) AS total_sampling_points,
    COUNT(DISTINCT parameter_name) AS total_parameters,
    COUNT(DISTINCT parameter_category) AS total_categories,
    COUNT(DISTINCT sampling_month) AS total_sampling_months
FROM water_quality_new;

SELECT
    sampling_point,
    COUNT(DISTINCT latitude, longitude) AS unique_coordinates,
    COUNT(DISTINCT location) AS unique_addresses
FROM water_quality_new
WHERE sampling_point IN ('CDG-7', 'KLT-4', 'MPG-5')
GROUP BY sampling_point;

SELECT
    river_name,
    sampling_point,
    sampling_month,
    COUNT(*) AS flagged_records
FROM water_quality_new
WHERE is_repeated_measurement = 1
GROUP BY
    river_name,
    sampling_point,
    sampling_month;
    
USE water_quality_db;

SHOW TABLES;

RENAME TABLE
    water_quality TO water_quality_old,
    water_quality_new TO water_quality;
    
SHOW TABLES;

DESCRIBE water_quality;

SELECT
    is_repeated_measurement,
    COUNT(*) AS total_records
FROM water_quality
GROUP BY is_repeated_measurement;

-- A.5.3 Measurement Completeness

WITH coverage AS (
    SELECT
        COUNT(*) AS total_records,
        COUNT(DISTINCT sampling_point) *
        COUNT(DISTINCT parameter_name) *
        COUNT(DISTINCT sampling_month) AS expected_records,
        COUNT(DISTINCT
            sampling_point,
            parameter_name,
            sampling_month
        ) AS unique_measurements
    FROM water_quality
)

SELECT
    total_records,
    expected_records,
    unique_measurements,
    total_records - unique_measurements AS excess_records,
    expected_records - unique_measurements AS missing_measurements,
    ROUND(
        unique_measurements * 100.0 / expected_records, 2
    ) AS completeness_rate
FROM coverage;

-- A.5.4 Data Quality Summary

SELECT
    COUNT(*) AS total_records,
    SUM(is_repeated_measurement = 1) AS flagged_records,
    SUM(is_repeated_measurement = 0) AS unflagged_records,
    SUM(is_repeated_measurement IS NULL) AS null_flags,
    ROUND(
        SUM(is_repeated_measurement = 1) * 100.0 / COUNT(*), 2
    ) AS flagged_rate
FROM water_quality;

/*
GENERAL DATA OVERVIEW - KEY FINDINGS

1. The dataset contains 10,911 measurement records
   across 23 rivers and 120 sampling points.

2. A total of 23 water quality parameters were
   monitored across four sampling periods in 2023.

3. The dataset contains 10,754 unique measurement
   combinations out of 11,040 expected combinations.

4. Measurement completeness reaches 97.41%,
   assuming full monitoring coverage.

5. A total of 286 measurement combinations are missing.

6. A total of 176 records (1.61%) are flagged as
   repeated measurements, representing 157 excess records.

7. All flagged records are associated with sampling
   point TRB-3 in Tarum Barat River in May 2023.

8. Flagged records are retained for transparency
   and further analytical consideration.
*/