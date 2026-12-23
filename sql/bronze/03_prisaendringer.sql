CREATE SCHEMA IF NOT EXISTS bronze;

CREATE OR REPLACE TABLE bronze.prisaendringer AS
SELECT
    * EXCLUDE (filename),
    filename          AS kildefil,
    current_timestamp AS indlaest_tid
FROM read_csv(
    'data/raw/*/prisaendringer.csv',
    header      = true,
    all_varchar = true,
    filename    = true
);