CREATE SCHEMA IF NOT EXISTS gold;

CREATE OR REPLACE TABLE gold.fact_prisaendring AS
SELECT
    t.dato_key,
    v.vare_key,
    p.listepris AS listepris_ny,
    p.kostpris AS kostpris_ny
FROM silver.prisaendringer p
JOIN gold.dim_vare v
    ON p.vare_nr = v.vare_nr
JOIN gold.dim_dato t
    ON t.dato = p.gyldig_fra;