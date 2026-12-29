import os
import duckdb
import time
import sys
from pathlib import Path
from datetime import datetime, timezone


ROOT = Path(__file__).resolve().parent.parent
os.chdir(ROOT)

con = duckdb.connect("data/autoparts.duckdb")

start_total = time.perf_counter()
startet = datetime.now(timezone.utc)

for f in sorted((Path("sql") / 'kontrol').glob("*.sql")):
    con.execute(f.read_text())

try:
    con.begin()

    jobs = con.execute("""
        SELECT lag, filnavn
        FROM kontrol.pipeline_kontrol
        WHERE aktiv = TRUE
        ORDER BY raekkefoelge
    """).fetchall()
    
    for layer, filename in jobs:
        f = Path("sql") / layer / filename
        sql = f.read_text()
        start = time.perf_counter()
        try:
            con.execute(sql)
        except duckdb.Error as e:
            print(f"Error in {f.name}: {e}")
            raise
        print(f" {time.perf_counter() - start:.2f}s", layer, f.name)

    must_have_rows = ["silver.varer", "silver.vaerksteder", "silver.ordrer", "silver.ordrelinjer", "gold.fact_ordrelinje"]

    for table in must_have_rows:
        count = con.execute(f"SELECT COUNT(*) FROM {table}").fetchall()[0][0]
        if count == 0:
            raise ValueError(f"{table} is empty")

    con.commit()

except Exception as e:
    print(f"failed to update: {e}")
    con.rollback()
    con.execute(
        "INSERT INTO kontrol.koersel_log VALUES (?, ?, ?, ?, ?)",
        [startet, "koersel fejlet", time.perf_counter() - start_total, None, str(e)]
    )
    sys.exit(1)

antal = con.execute("SELECT COUNT(*) FROM gold.fact_ordrelinje").fetchall()[0][0]
con.execute(
    "INSERT INTO kontrol.koersel_log VALUES (?, ?, ?, ?, ?)",
    [startet, "koersel ok", time.perf_counter() - start_total, antal, None]
)

tables = con.execute("""
    SELECT schema_name, table_name, estimated_size
    FROM duckdb_tables()
    ORDER BY schema_name, table_name
""").fetchall()

for schema, table, row_count in tables:
    print(f"{schema}.{table}  {row_count}")

print(f"ok, Total {time.perf_counter() - start_total:.2f} s")

con.close()
