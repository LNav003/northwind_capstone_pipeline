from src.db_connector import execute_sql_file
from src.stage_raw_data import run_staging
from src.transform_warehouse import run_transformations
from src.config import DW_SCHEMA

def main():
    print("=== Step 1: Creating Databases and Schemas (stg, dw) ===")
    execute_sql_file("sql/01_create_db_and_schemas.sql")

    print("\n=== Step 2: Extracting Raw CSVs & Loading into stg ===")
    run_staging()

    print("\n=== Step 3: Creating Warehouse Tables & Date Dimension (dw) ===")
    execute_sql_file("sql/03_create_warehouse.sql", DW_SCHEMA)

    print("\n=== Step 4: Transforming & Upserting Data (stg -> dw) ===")
    run_transformations()

    print("\n=== Pipeline Execution Completed Successfully! ===")

if __name__ == "__main__":
    main()
