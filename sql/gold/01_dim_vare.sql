CREATE SCHEMA IF NOT EXISTS gold;

CREATE OR REPLACE TABLE gold.dim_vare AS
SELECT
    ROW_NUMBER() OVER (ORDER BY vare_nr) AS vare_key,
    vare_nr,
    navn,
    varegruppe,
    maerke
FROM silver.varer;