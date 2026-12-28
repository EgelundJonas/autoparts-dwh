CREATE TABLE IF NOT EXISTS kontrol.koersel_log (
    starttidspunkt        TIMESTAMPTZ,
    status                VARCHAR,
    varighed_sek          DOUBLE,
    antal_ordrelinjer     BIGINT,
    fejlbesked            VARCHAR

);