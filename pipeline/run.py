import os
import duckdb
import time
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)

con = duckdb.connect("data/autoparts.duckdb")

LAYERS = ["bronze", "silver", "gold"]

start_total = time.perf_counter()

try:
    con.begin()

    for layer in LAYERS:
        print(layer)
        files = sorted((Path("sql") / layer).glob("*.sql"))
        if not files:
            print("OBS: no files")
        for f in files:
            sql = f.read_text()
            start = time.perf_counter()
            try:
                con.execute(sql)
            except duckdb.Error as e:
                print(f"Error in {f.name}: {e}")      
                raise
            print(f" {time.perf_counter() - start:.2f}s", f.name)

    con.commit()

except Exception:
    print("failed to update")
    con.rollback()
    sys.exit(1)

tables = con.execute("""
    SELECT schema_name, table_name, estimated_size
    FROM duckdb_tables()
    ORDER BY schema_name, table_name
""").fetchall()

for schema, table, row_count in tables:
    print(f"{schema}.{table}  {row_count}")

print(f"ok, Total {time.perf_counter() - start_total:.2f} s")

con.close()
