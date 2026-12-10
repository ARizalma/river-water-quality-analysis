-- ==========================================
-- A. GENERAL DATA OVERVIEW
-- ==========================================

USE water_quality_db;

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
    measurement_value;