import os
from sqlalchemy import create_engine, text
from urllib.parse import quote_plus
from src.config import DB_HOST, DB_PORT, DB_USER, DB_PASSWORD

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))

def get_engine(schema_name=None):
    encoded_password = quote_plus(DB_PASSWORD)
    if schema_name:
        url = f"mysql+pymysql://{DB_USER}:{encoded_password}@{DB_HOST}:{DB_PORT}/{schema_name}"
    else:
        url = f"mysql+pymysql://{DB_USER}:{encoded_password}@{DB_HOST}:{DB_PORT}/"
    return create_engine(url)

def execute_sql_file(filepath, schema_name=None):
    full_path = filepath if os.path.isabs(filepath) else os.path.join(PROJECT_ROOT, filepath)
    engine = get_engine(schema_name)
    with open(full_path, "r", encoding="utf-8") as f:
        sql_script = f.read()
    
    statements = [stmt.strip() for stmt in sql_script.split(";") if stmt.strip()]
    with engine.begin() as conn:
        for stmt in statements:
            conn.execute(text(stmt))
    print(f"Successfully executed: {filepath}")
