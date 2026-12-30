# autoparts-dwh

A small data warehouse demo on synthetic auto parts data. I load monthly CSV files into bronze, clean them in silver and build a star schema in gold. The reports use it to answer pricing questions about margin, discount and price changes.

Built with Python, DuckDB and SQL. I also did one step in PySpark on Microsoft Fabric, where the gold tables feed a semantic model and a small Power BI report.

## Layers
- bronze: the raw files as text, plus source file and load time. A watermark makes sure only new months are loaded.
- silver: correct types, no duplicates. Order lines I can't trust go to `silver.afviste_ordrelinjer` with a reason.
- gold: the star schema, see below.

`pipeline/run.py` runs the SQL files in the order given by a control table. It is all one transaction, so if one file fails, nothing is changed. `kontrol.koersel_log` has a row for each run.

## How to run
```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
.venv/bin/python pipeline/run.py
```

The check and the reports need the DuckDB CLI:
```bash
duckdb -readonly data/autoparts.duckdb < tests/afstemning.sql
duckdb -readonly data/autoparts.duckdb < sql/rapporter/01_daekningsgrad.sql
```

The check should show a difference of 0. For order lines: 8,868 in bronze = 8,665 in silver + 83 rejected + 120 duplicates.

## Data model
| Table | One row is | Key |
|---|---|---|
| `fact_ordrelinje` | one line on an order | `ordre_nr` + `linje_nr` |
| `fact_prisaendring` | one price change on a product | `vare_key` + `dato_key` |
| `dim_vare` | one product | `vare_key` |
| `dim_vaerksted` | one version of a workshop (SCD2) | `vaerksted_key` |
| `dim_dato` | one day | `dato_key` |

Workshops can change region and customer group during the year. An order line points to the version that was valid on the order date.

## Known limitations
- If an old month is corrected at the source, the watermark does not pick it up.
- I reject negative quantities. They could be returns, but the data doesn't say.

The data in `data/raw/` is generated and contains errors on purpose.
