CREATE SCHEMA IF NOT EXISTS kontrol;

CREATE TABLE IF NOT EXISTS kontrol.pipeline_kontrol (
    lag VARCHAR,
    filnavn VARCHAR,
    raekkefoelge INTEGER NOT NULL,
    aktiv BOOLEAN DEFAULT true,
    watermark VARCHAR,
    PRIMARY KEY (lag, filnavn)
);