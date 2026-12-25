CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE TABLE silver.vaerksteder AS
SELECT
    TRIM(UPPER(vaerksted_nr)) AS vaerksted_nr,
    CAST(regexp_extract(kildefil, '\d{4}-\d{2}') || '-01' AS DATE) AS maaned,
    TRIM(navn) AS navn,
    UPPER(TRIM("by")[1]) || LOWER(TRIM("by")[2:]) AS "by",
    TRIM(region) AS region,
    TRIM(kundegruppe) AS kundegruppe,
    kildefil
FROM bronze.vaerksteder
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY TRIM(UPPER(vaerksted_nr)), CAST(regexp_extract(kildefil, '\d{4}-\d{2}') || '-01' AS DATE)
    ORDER BY kildefil DESC
) = 1;