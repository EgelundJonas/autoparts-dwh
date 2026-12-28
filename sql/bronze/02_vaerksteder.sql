CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.vaerksteder (
    vaerksted_nr VARCHAR,
    navn VARCHAR,
    "by" VARCHAR,
    region VARCHAR,
    kundegruppe VARCHAR,
    kildefil VARCHAR,
    indlaest_tid  TIMESTAMPTZ
);

INSERT INTO bronze.vaerksteder
SELECT 
    * EXCLUDE (filename),
    filename          AS kildefil,
    current_timestamp AS indlaest_tid
FROM read_csv(
    'data/raw/*/vaerksteder.csv',
    header      = true,
    all_varchar = true,
    filename    = true
)
WHERE regexp_extract(filename, '\d{4}-\d{2}') > (
    SELECT COALESCE(watermark, '1999-00')
    FROM kontrol.pipeline_kontrol
    WHERE lag = 'bronze' AND filnavn = '02_vaerksteder.sql'
);
UPDATE kontrol.pipeline_kontrol
SET watermark = (
    SELECT MAX(regexp_extract(kildefil, '\d{4}-\d{2}'))
    FROM bronze.vaerksteder
)
WHERE lag = 'bronze' AND filnavn = '02_vaerksteder.sql';