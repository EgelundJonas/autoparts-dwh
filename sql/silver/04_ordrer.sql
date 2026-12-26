CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE TABLE silver.ordrer AS
SELECT
    CAST(TRIM(ordre_nr) AS INTEGER) AS ordre_nr,
    CAST(coalesce(
        try_strptime(ordre_dato, '%Y-%m-%d'),
        try_strptime(ordre_dato, '%d-%m-%Y')
    ) AS DATE) AS ordre_dato,
    TRIM(coalesce(UPPER(vaerksted_nr), 'UKENDT')) AS vaerksted_nr,
    kildefil
FROM bronze.ordrer
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY CAST(TRIM(ordre_nr) AS INTEGER)
    ORDER BY kildefil DESC
) = 1;