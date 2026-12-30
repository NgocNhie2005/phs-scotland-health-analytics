-- Silver Layer: A&E Level 1 (Hospital Activity & Wait Times)
-- Filters out AttendanceCategory = 'All' to prevent double-counting (Unplanned + New planned)
CREATE OR REPLACE TABLE silver.ae_level1_activity AS
SELECT
    CAST(Month AS VARCHAR) AS month_code,
    CAST(LEFT(CAST(Month AS VARCHAR), 4) AS INT) AS year,
    CAST(RIGHT(CAST(Month AS VARCHAR), 2) AS INT) AS month_num,
    TRIM(HBName) AS hb_name,
    TRIM(HospitalName) AS hospital_name,
    TRIM(DepartmentType) AS department_type,
    TRIM(AttendanceCategory) AS attendance_category,
    COALESCE(NumberOfAttendancesAll, 0) AS attendances_all,
    COALESCE(NumberWithin4HoursAll, 0) AS within_4h_all,
    COALESCE(NumberOver4HoursAll, 0) AS over_4h_all,
    COALESCE(NumberOver8HoursEpisode, 0) AS over_8h_episode,
    COALESCE(NumberOver12HoursEpisode, 0) AS over_12h_episode
FROM bronze.ae_level1_activity
WHERE AttendanceCategory != 'All'
  AND Month IS NOT NULL;

-- Silver Layer: A&E Level 2 (Patient Demographics & Deprivation)
CREATE OR REPLACE TABLE silver.ae_level2_demographics AS
SELECT
    CAST(Month AS VARCHAR) AS month_code,
    CAST(LEFT(CAST(Month AS VARCHAR), 4) AS INT) AS year,
    CAST(RIGHT(CAST(Month AS VARCHAR), 2) AS INT) AS month_num,
    TRIM(HBName) AS hb_name,
    TRIM(DepartmentType) AS department_type,
    TRIM(Age) AS age_group,
    TRIM(Sex) AS sex,
    Deprivation AS deprivation_quintile,
    COALESCE(NumberOfAttendances, 0) AS attendances
FROM bronze.ae_level2_demographics
WHERE Month IS NOT NULL;
