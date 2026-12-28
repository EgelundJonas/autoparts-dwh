CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.ordrer (
    ordre_nr VARCHAR,
    ordre_dato  VARCHAR,
    vaerksted_nr VARCHAR,
    kildefil VARCHAR,
    indlaest_tid  TIMESTAMPTZ
);

INSERT INTO bronze.ordrer
SELECT 
    * EXCLUDE (filename),
    filename          AS kildefil,
    current_timestamp AS indlaest_tid
FROM read_csv(
    'data/raw/*/ordrer.csv',
    header      = true,
    all_varchar = true,
    filename    = true
)
WHERE regexp_extract(filename, '\d{4}-\d{2}') > (
    SELECT COALESCE(watermark, '1999-00')
    FROM kontrol.pipeline_kontrol
    WHERE lag = 'bronze' AND filnavn = '04_ordrer.sql'
);
UPDATE kontrol.pipeline_kontrol
SET watermark = (
    SELECT MAX(regexp_extract(kildefil, '\d{4}-\d{2}'))
    FROM bronze.ordrer
)
WHERE lag = 'bronze' AND filnavn = '04_ordrer.sql';