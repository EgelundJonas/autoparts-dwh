# autoparts-dwh

A small data warehouse demo on synthetic auto parts data: raw files go through bronze, silver and gold into a Kimball star schema that answers pricing questions (margin, discount, price changes).

**Stack:** Python, DuckDB, SQL (PySpark for one step).

## Data
`data/raw/<YYYY-MM>/` holds synthetic monthly extracts from a fictional ERP system (Jan–Dec 2026), one batch per month:

| File | Content |
|---|---|
| `varer.csv` | Products (full snapshot) |
| `vaerksteder.csv` | Workshops/customers (full snapshot; region and customer group can change) |
| `prisaendringer.csv` | List and cost price changes |
| `ordrer.csv` | Order headers |
| `ordrelinjer.csv` | Order lines with list, net and cost price |

The data is generated, not real, and contains deliberate quality issues (duplicates, missing values, wrong types, unknown keys).

## Status
Work in progress.

## How to run
_(coming)_
