!pip install -q duckdb

import duckdb
import pandas as pd
from pathlib import Path
from google.colab import drive

drive.mount('/content/drive')

RAW_DIR = Path('/content/drive/MyDrive/PHS_Project/data/raw')
DB_PATH = Path('/content/drive/MyDrive/PHS_Project/phs_scotland.duckdb')

con = duckdb.connect(str(DB_PATH))
con.execute("CREATE SCHEMA IF NOT EXISTS bronze;")
con.execute("CREATE SCHEMA IF NOT EXISTS silver;")
con.execute("CREATE SCHEMA IF NOT EXISTS gold;")

print("Environment ready! CSV files found in raw directory:")
for f in sorted(RAW_DIR.rglob('*.csv')):
    print(f" - {f.relative_to(RAW_DIR)}")

tables = {
    "ae_level1_activity": "A&E/Level_1_Activity.csv",
    "ae_level2_demographics": "A&E/Level_2_Demographics.csv",
    "admissions": "Unintentional_Injuries/Admissions.csv",
    "deaths": "Unintentional_Injuries/Deaths.csv",
    "population_ca": "ca2019_pop_est_20072026.csv",
    # "prescribing_a": "Prescribing/File_A_2019-21.csv",
    # "prescribing_b": "Prescribing/File_B_2022-24.csv",
    # "prescribing_c": "Prescribing/File_C_2025-26.csv",
}

print("=== STARTING BRONZE LAYER INGESTION ===")
summary = []

for table_name, rel_path in tables.items():
    file_path = RAW_DIR / rel_path
    if not file_path.exists():
        print(f"[SKIPPED] File not found: {rel_path}")
        continue

    # Load raw CSV directly into the bronze schema
    con.execute(f"""
        CREATE OR REPLACE TABLE bronze.{table_name} AS
        SELECT * FROM read_csv_auto('{file_path}', ignore_errors=true);
    """)

    # Basic data quality metadata check (row & column counts)
    row_count = con.execute(f"SELECT COUNT(*) FROM bronze.{table_name}").fetchone()[0]
    col_count = con.execute(f"""
        SELECT COUNT(*) FROM information_schema.columns
        WHERE table_schema = 'bronze' AND table_name = '{table_name}'
    """).fetchone()[0]

    summary.append({
        "Table": f"bronze.{table_name}",
        "Source File": rel_path,
        "Rows": f"{row_count:,}",
        "Columns": col_count
    })

pd.DataFrame(summary)
