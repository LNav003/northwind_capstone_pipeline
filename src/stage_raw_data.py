import os
import sys
import ssl
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

ssl._create_default_https_context = ssl._create_unverified_context

import pandas as pd
from src.db_connector import get_engine, execute_sql_file
from src.config import STG_SCHEMA

HOST = "raw." + "githubusercontent.com"
REPO = "graphql-compose/graphql-compose-examples"
BRANCH = "master/examples/northwind/data/csv"
BASE_URL = f"https://{HOST}/{REPO}/{BRANCH}"

TABLES = [
    "categories",
    "customers",
    "employee_territories",
    "employees",
    "order_details",
    "orders",
    "products",
    "regions",
    "shippers",
    "suppliers",
    "territories"
]

def run_staging():
    os.makedirs("data/raw", exist_ok=True)
    execute_sql_file("sql/02_create_staging.sql", STG_SCHEMA)
    engine = get_engine(STG_SCHEMA)

    for table in TABLES:
        url = f"{BASE_URL}/{table}.csv"
        raw_filepath = f"data/raw/raw_{table}.csv"
        
        df = pd.read_csv(url)
        df.to_csv(raw_filepath, index=False)
        
        df.to_sql(table, con=engine, if_exists="append", index=False)
        print(f"Loaded 1:1 into {STG_SCHEMA}.{table} ({len(df)} rows)")

if __name__ == "__main__":
    run_staging()
