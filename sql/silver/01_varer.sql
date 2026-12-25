CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE TABLE silver.varer AS
SELECT
    TRIM(UPPER(vare_nr))    AS vare_nr,
    TRIM(navn)              AS navn,
    TRIM(varegruppe)        AS varegruppe,
    TRIM(maerke)            AS maerke,
    kildefil
FROM bronze.varer
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY TRIM(UPPER(vare_nr))
    ORDER BY kildefil DESC
) = 1;