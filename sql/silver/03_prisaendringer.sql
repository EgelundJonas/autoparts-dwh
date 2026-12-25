CREATE SCHEMA IF NOT EXISTS silver;

CREATE OR REPLACE TABLE silver.prisaendringer AS
SELECT
    TRIM(UPPER(vare_nr)) AS vare_nr,
    CAST(TRIM(gyldig_fra) AS DATE) AS gyldig_fra,
    CAST(TRIM(REPLACE(listepris, ',', '.')) AS DECIMAL(10,2)) AS listepris,
    CAST(TRIM(REPLACE(kostpris, ',', '.')) AS DECIMAL(10,2)) AS kostpris,
    kildefil
FROM bronze.prisaendringer
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY TRIM(UPPER(vare_nr)), CAST(TRIM(gyldig_fra) AS DATE)
    ORDER BY kildefil DESC) = 1;