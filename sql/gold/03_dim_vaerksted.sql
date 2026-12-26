CREATE SCHEMA IF NOT EXISTS gold;

CREATE OR REPLACE TABLE gold.dim_vaerksted AS
WITH aendringer AS (
    SELECT
        vaerksted_nr,
        maaned,
        navn,
        "by",
        region,
        kundegruppe,
        LAG(kundegruppe) OVER (
            PARTITION BY vaerksted_nr
            ORDER BY maaned
        ) AS forrige_kundegruppe,
        LAG(region) OVER (
            PARTITION BY vaerksted_nr
            ORDER BY maaned
        ) AS forrige_region
    FROM silver.vaerksteder
    QUALIFY forrige_kundegruppe IS NULL
         OR kundegruppe <> forrige_kundegruppe
         OR region <> forrige_region
),
perioder AS (
    SELECT
        vaerksted_nr,
        navn,
        "by",
        region,
        kundegruppe,
        maaned AS gyldig_fra,
        LEAD(maaned) OVER (
            PARTITION BY vaerksted_nr
            ORDER BY maaned
        ) AS naeste
    FROM aendringer
)
SELECT
    ROW_NUMBER() OVER (ORDER BY vaerksted_nr, gyldig_fra) AS vaerksted_key,
    vaerksted_nr,
    navn,
    "by",
    region,
    kundegruppe,
    gyldig_fra,
    COALESCE(naeste - 1, DATE '9999-12-31') AS gyldig_til,
    naeste IS NULL AS er_aktuel
FROM perioder

UNION ALL

SELECT
    -1,
    'UKENDT',
    'Ukendt',
    'Ukendt',
    'Ukendt',
    'Ukendt',
    DATE '1900-01-01',
    DATE '9999-12-31',
    TRUE;