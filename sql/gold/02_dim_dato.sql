CREATE SCHEMA IF NOT EXISTS gold;

CREATE OR REPLACE TABLE gold.dim_dato AS
WITH dage AS (
    SELECT CAST(d AS DATE) AS dato
    FROM generate_series(DATE '2026-01-01', DATE '2026-12-31', INTERVAL 1 DAY) AS t(d)
)
SELECT
    CAST(strftime(dato, '%Y%m%d') AS INTEGER ) AS dato_key,
    dato,
    weekofyear(dato) AS uge,
    month(dato) AS maaned,
    quarter(dato) AS kvartal,
    year(dato) AS aar,
    isodow(dato) AS ugedag
FROM dage;