CREATE SCHEMA IF NOT EXISTS bronze;

CREATE TABLE IF NOT EXISTS bronze.ordrelinjer (
    ordre_nr VARCHAR,
    linje_nr  VARCHAR,
    vare_nr VARCHAR,
    antal VARCHAR,
    listepris VARCHAR,
    nettopris VARCHAR,
    kostpris VARCHAR,
    kildefil VARCHAR,
    indlaest_tid  TIMESTAMPTZ
);

INSERT INTO bronze.ordrelinjer
SELECT 
    * EXCLUDE (filename),
    filename          AS kildefil,
    current_timestamp AS indlaest_tid
FROM read_csv(
    'data/raw/*/ordrelinjer.csv',
    header      = true,
    all_varchar = true,
    filename    = true
)
WHERE regexp_extract(filename, '\d{4}-\d{2}') > (
    SELECT COALESCE(watermark, '1999-00')
    FROM kontrol.pipeline_kontrol
    WHERE lag = 'bronze' AND filnavn = '05_ordrelinjer.sql'
);
UPDATE kontrol.pipeline_kontrol
SET watermark = (
    SELECT MAX(regexp_extract(kildefil, '\d{4}-\d{2}'))
    FROM bronze.ordrelinjer
)
WHERE lag = 'bronze' AND filnavn = '05_ordrelinjer.sql';