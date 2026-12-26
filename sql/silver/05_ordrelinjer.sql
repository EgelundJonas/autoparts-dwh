CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE TEMP TABLE ordrelinjer_vurderet AS
WITH renset AS (
    SELECT
        CAST(TRIM(ordre_nr) AS INTEGER) AS ordre_nr,
        CAST(TRIM(linje_nr) AS INTEGER) AS linje_nr,
        TRIM(UPPER(vare_nr)) AS vare_nr,
        CAST(TRIM(REPLACE(antal, 'stk', '')) AS INTEGER) AS antal,
        CAST(TRIM(REPLACE(listepris, ',', '.')) AS DECIMAL(10,2)) AS listepris,
        CAST(TRIM(REPLACE(nettopris, ',', '.')) AS DECIMAL(10,2)) AS nettopris,
        CAST(TRIM(REPLACE(kostpris, ',', '.')) AS DECIMAL(10,2)) AS kostpris,
        kildefil
    FROM bronze.ordrelinjer
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY CAST(TRIM(ordre_nr) AS INTEGER), CAST(TRIM(linje_nr) AS INTEGER)
        ORDER BY kildefil DESC
    ) = 1
)
SELECT
    r.*,
    CASE
        WHEN v.vare_nr IS NULL THEN 'ukendt vare'
        WHEN r.antal IS NULL OR r.antal <= 0 THEN 'ugyldigt antal'
        WHEN r.nettopris IS NULL THEN 'mangler nettopris'
    END AS aarsag
FROM renset r
LEFT JOIN silver.varer v ON v.vare_nr = r.vare_nr;

CREATE OR REPLACE TABLE silver.ordrelinjer AS
SELECT * EXCLUDE (aarsag)
FROM ordrelinjer_vurderet
WHERE aarsag IS NULL;

CREATE OR REPLACE TABLE silver.afviste_ordrelinjer AS
SELECT *
FROM ordrelinjer_vurderet
WHERE aarsag IS NOT NULL;

DROP TABLE ordrelinjer_vurderet;