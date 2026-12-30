-- Gold Layer: Elderly Falls Per Capita (National 2015-2024)
CREATE OR REPLACE TABLE gold.fact_falls_national_per_capita AS
WITH nat_falls AS (
    SELECT
        cal_year,
        SUM(total_admissions) AS national_admissions,
        SUM(total_deaths) AS national_deaths
    FROM gold.fact_elderly_falls_trend
    GROUP BY 1
),
nat_pop AS (
    SELECT
        cal_year,
        pop_all_ages,
        pop_65plus,
        pct_elderly
    FROM silver.population_ca_65plus
    WHERE ca_code = 'S92000003' -- Scotland National Total
)
SELECT
    f.cal_year,
    p.pop_65plus,
    p.pct_elderly,
    f.national_admissions,
    f.national_deaths,
    ROUND(100000.0 * f.national_admissions / NULLIF(p.pop_65plus, 0), 1) AS adm_rate_per_100k_65plus,
    ROUND(100000.0 * f.national_deaths / NULLIF(p.pop_65plus, 0), 1) AS death_rate_per_100k_65plus
FROM nat_falls f
INNER JOIN nat_pop p ON f.cal_year = p.cal_year
ORDER BY f.cal_year;

-- Gold Layer: Elderly Falls Per Capita across 32 Council Areas
CREATE OR REPLACE TABLE gold.fact_falls_by_council_per_capita AS
WITH ca_falls AS (
    SELECT
        cal_year,
        ca_name,
        SUM(total_admissions) AS total_admissions,
        SUM(total_deaths) AS total_deaths,
        SUM(CASE WHEN injury_location = 'Home' THEN total_admissions ELSE 0 END) AS home_admissions
    FROM gold.fact_elderly_falls_trend
    GROUP BY 1, 2
),
ca_pop AS (
    SELECT
        p.cal_year,
        m.ca_name,
        p.pop_65plus,
        p.pct_elderly
    FROM silver.population_ca_65plus p
    INNER JOIN silver.dim_ca_mapping m ON p.ca_code = m.ca_code
)
SELECT
    f.cal_year,
    f.ca_name,
    p.pop_65plus,
    p.pct_elderly,
    f.total_admissions,
    f.total_deaths,
    f.home_admissions,
    ROUND(100.0 * f.home_admissions / NULLIF(f.total_admissions, 0), 1) AS pct_falls_at_home,
    ROUND(100000.0 * f.total_admissions / NULLIF(p.pop_65plus, 0), 1) AS adm_rate_per_100k_65plus,
    ROUND(100000.0 * f.total_deaths / NULLIF(p.pop_65plus, 0), 1) AS death_rate_per_100k_65plus,
    DENSE_RANK() OVER (
        PARTITION BY f.cal_year
        ORDER BY (100000.0 * f.total_admissions / NULLIF(p.pop_65plus, 0)) DESC
    ) AS rate_rank
FROM ca_falls f
INNER JOIN ca_pop p
    ON f.cal_year = p.cal_year AND f.ca_name = p.ca_name
ORDER BY f.cal_year DESC, rate_rank ASC;
