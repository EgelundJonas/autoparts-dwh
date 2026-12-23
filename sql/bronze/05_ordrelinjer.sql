CREATE SCHEMA IF NOT EXISTS bronze;

CREATE OR REPLACE TABLE bronze.ordrelinjer AS
SELECT
    * EXCLUDE (filename),
    filename          AS kildefil,
    current_timestamp AS indlaest_tid
FROM read_csv(
    'data/raw/*/ordrelinjer.csv',
    header      = true,
    all_varchar = true,
    filename    = true
);