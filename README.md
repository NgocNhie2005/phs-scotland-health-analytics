# The Unbroken Fall: Telling Scotland's Health Story
![The Unbroken Fall Poster](outputs/poster.png)
[Download Full Poster (PDF)](outputs/poster.pdf)
## Introduction

This project is an end-to-end Data Engineering and Data Analytics case study using open datasets from Public Health Scotland (PHS) and National Records of Scotland (NRS). Through a Medallion Architecture ELT pipeline (Bronze, Silver, and Gold layers) built with Python and DuckDB SQL, I investigate why hospital admission rates for falls among adults aged 65+ in Scotland have stayed nearly flat over the past decade while an ageing population and regional disparities turn this into a growing public health challenge.

## Background

Scotland is experiencing a steady demographic shift as the proportion of older adults increases each year. Unintentional falls are one of the leading causes of emergency hospital admissions and preventable deaths among people aged 65 and over, placing sustained downstream pressure on Accident and Emergency (A&E) departments.

This analysis aligns with the Public Health Scotland 10-Year Strategy (particularly the *Prevention-focused system* and *Places and community* pillars) by asking three core questions:
* Have fall admission and death rates actually improved over the last decade once population growth is accounted for?
* How wide is the gap in elderly fall burden across Scotland's 32 council areas?
* Where do these falls happen most often, and how do they relate to ongoing A&E waiting-time pressure?

## Tools I Used

* **DuckDB:** Used as the analytical database engine (PostgreSQL-compatible SQL) to build the Bronze, Silver, and Gold schemas, write CTEs and window functions (`DENSE_RANK`, `LAG`, rolling 3-year averages), and aggregate large CSV datasets quickly.
* **Python (`pandas`, `duckdb`, `pathlib`):** Automated raw file ingestion from nested folders, metadata row/column checks, and data export.
* **Matplotlib:** Generated four 300 DPI publication-ready figures with consistent teal and crimson visual styling.
* **Canva:** Designed the final executive data storytelling poster combining the four figures, key metrics, and policy recommendations.
* **Google Colab & Google Drive:** Provided the cloud notebook environment and storage for raw datasets and the DuckDB database file.
* **Git & GitHub:** Managed version control with separate SQL scripts for cleaning and analytics marts alongside the runnable notebook.

## The Analysis

### Data Sources & Preparation
The pipeline integrates five datasets:
* **Unintentional Injuries:** `Admissions.csv` (financial years 2015/16 to 2024/25) and `Deaths.csv` (calendar years 2015 to 2024).
* **A&E Activity & Demographics:** `Level_1_Activity.csv` and `Level_2_Demographics.csv`.
* **Population Estimates:** `ca2019_pop_est_20072026.csv` (1981 to 2025, single-year age columns `Age0` through `Age90plus`).

Before running any analysis, the Silver layer applied three key transformations:
1. Filtered out aggregate `'All'` rows in `AttendanceCategory` and `InjuryType` to prevent double-counting.
2. Harmonized financial years (such as `2023/24`) in `Admissions.csv` to base calendar years (`2023`) so they align cleanly with `Deaths.csv` and population figures.
3. Built a 32-council crosswalk table (`silver.dim_ca_mapping`) to bridge GSS codes (`S12...`) in the population dataset with text `CAName` values in the injury datasets.

### Key Findings (2015 to 2024)
* **Ageing Drives Volume:** Scotland's 65+ population grew by **15.9%** (from **984,500**, or 18.40% of the population, in 2015 to **1,141,226**, or 20.59%, in 2024).
* **Flat Admission Rates, Surging Mortality:** Total elderly fall admissions rose **19.1%** (20,767 to 24,740), while the admission rate per 100,000 older adults stayed nearly flat (**2,109.4** in 2015 and **2,167.8** in 2024). In contrast, fall-related **deaths surged 71.4%** (718 to 1,231), pushing the death rate per 100,000 up **48.0%** (from **72.9** to **107.9**).
* **A 3.4x Regional Gap:** In 2024, **Dundee City** recorded **3,426.3** fall admissions per 100,000 older adults, which is **3.37 times higher** than **Moray** (**1,017.2**). At the same time, remote and island councils such as **Shetland Islands** (173.4 deaths per 100k) and **Moray** (142.8 deaths per 100k) experienced lower admission rates alongside disproportionately high mortality.
* **Home as the Primary Setting:** Across most Scottish council areas, over **60%** of recorded elderly fall admissions occurred at **Home** (for example, Dundee City 66.8%, Fife 64.3%, Aberdeenshire 70.1%, and Moray 72.8%). Glasgow City reported 32.1% at Home due to higher `'Not applicable'` and `'Unknown'` coding, pointing to a surveillance consistency gap.
* **Downstream A&E Pressure:** Type 1 major Emergency Departments show persistent waiting-time strain across 2018 to 2025, with high shares of patients waiting over 4 hours and over 12 hours during winter peaks.

## What I Learned

* **Always Normalize Before Comparing:** Looking at raw counts alone makes Glasgow or Fife appear to carry the largest burden simply because of population size. Computing rates per 100,000 older adults revealed Dundee City as the highest-rate council and uncovered elevated rural mortality.
* **Real-World Data Requires Crosswalks and Careful Cleaning:** Official public datasets rarely share identical schemas. Mapping `S12` GSS codes to text names, aligning financial years with calendar years, and spotting aggregate `'All'` rows were essential to produce trustworthy numbers.
* **Structuring SQL with Medallion Layers Pays Off:** Separating raw ingestion (Bronze), cleaning (Silver), and analytical marts (Gold) made debugging much easier and kept the code readable for anyone reviewing the repository.
* **Data Quality Shapes Insights:** The unusually low share of `'Home'` falls recorded in Glasgow City taught me to verify coding practices before drawing policy conclusions from a single metric.

## Conclusions

Scotland's elderly falls challenge is not driven by worsening individual admission rates, but by the combination of a rapidly growing 65+ population, sharply rising mortality, and wide geographic inequality. Tackling this effectively requires three targeted actions:
1. **Prioritise High-Burden Councils:** Direct falls-prevention funding toward high-rate areas such as Dundee City, Glasgow City, Fife, and Argyll and Bute instead of relying on flat national allocations.
2. **Scale Home-Safety Prevention:** Because most recorded falls happen at home, expand community occupational therapy, grab-rail installations, lighting upgrades, and medication reviews for older adults living independently.
3. **Close the Rural Mortality Gap and Standardise Data:** Strengthen rapid-response care in rural and island councils (such as Shetland Islands, Moray, and Orkney) and standardise `InjuryLocation` reporting across hospitals to improve public health monitoring.

---

**Author:** Nguyễn Ngọc Nhi  
**Degree:** Final-Year B.Sc. Student in Computer Science and Engineering, Vietnamese-German University (VGU)
