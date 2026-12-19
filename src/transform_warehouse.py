import os
import sys
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from src.db_connector import execute_sql_file
from src.config import DW_SCHEMA

def run_transformations():
    execute_sql_file("sql/04_upsert_dimensions.sql", DW_SCHEMA)
    execute_sql_file("sql/05_upsert_fact_sales.sql", DW_SCHEMA)
    print("Warehouse dimensions and fact_sales successfully loaded!")

if __name__ == "__main__":
    run_transformations()
