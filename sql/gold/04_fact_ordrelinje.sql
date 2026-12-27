CREATE SCHEMA IF NOT EXISTS gold;

CREATE OR REPLACE TABLE gold.fact_ordrelinje AS
SELECT
    l.ordre_nr,
    l.linje_nr,
    t.dato_key,
    d.vaerksted_key,
    v.vare_key,
    l.antal,
    l.listepris,
    l.nettopris,
    l.kostpris,
    l.antal * l.nettopris AS omsaetning,
    l.antal * (l.nettopris - l.kostpris) AS daekningsbidrag
FROM silver.ordrelinjer l
JOIN silver.ordrer o
    ON o.ordre_nr = l.ordre_nr
JOIN gold.dim_vaerksted d
    ON d.vaerksted_nr = o.vaerksted_nr
    AND o.ordre_dato BETWEEN d.gyldig_fra AND d.gyldig_til
JOIN gold.dim_vare v
    ON v.vare_nr = l.vare_nr
JOIN gold.dim_dato t
    ON t.dato = o.ordre_dato;