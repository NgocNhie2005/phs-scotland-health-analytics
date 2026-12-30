-- Silver Layer: Unintentional Injuries - Admissions
-- Harmonizes Financial Year ('2023/24') to base calendar year (2023) & removes 'All' aggregate rows
CREATE OR REPLACE TABLE silver.admissions AS
SELECT
    TRIM(Year) AS financial_year,
    CAST(SPLIT_PART(TRIM(Year), '/', 1) AS INT) AS cal_year,
    TRIM(HBR) AS hb_code,
    TRIM(CAName) AS ca_name,
    TRIM(HSCPName) AS hscp_name,
    TRIM(AgeGroup) AS age_group,
    TRIM(Sex) AS sex,
    TRIM(InjuryLocation) AS injury_location,
    TRIM(InjuryType) AS injury_type,
    COALESCE(Number, 0) AS admissions_count
FROM bronze.admissions
WHERE InjuryType != 'All'
  AND Year IS NOT NULL;

-- Silver Layer: Unintentional Injuries - Deaths
CREATE OR REPLACE TABLE silver.deaths AS
SELECT
    CAST(Year AS INT) AS cal_year,
    TRIM(HBR) AS hb_code,
    TRIM(CAName) AS ca_name,
    TRIM(HSCPName) AS hscp_name,
    TRIM(AgeGroup) AS age_group,
    TRIM(Sex) AS sex,
    TRIM(InjuryLocation) AS injury_location,
    TRIM(InjuryType) AS injury_type,
    COALESCE(Number, 0) AS deaths_count
FROM bronze.deaths
WHERE InjuryType != 'All'
  AND Year IS NOT NULL;
