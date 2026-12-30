SELECT
    f.ordre_nr,
    f.linje_nr,
    t.dato,
    d.vaerksted_nr,
    d.kundegruppe,
    v.vare_nr,
    v.varegruppe,
    f.antal,
    f.listepris,
    f.nettopris,
    f.kostpris,
    f.daekningsbidrag,
    ROUND(100.0 * f.daekningsbidrag / f.omsaetning, 1) AS daekningsgrad_pct
FROM gold.fact_ordrelinje f
JOIN gold.dim_dato t ON t.dato_key = f.dato_key
JOIN gold.dim_vaerksted d ON d.vaerksted_key = f.vaerksted_key
JOIN gold.dim_vare v ON v.vare_key = f.vare_key
WHERE f.daekningsbidrag < 0.05 * f.omsaetning
ORDER BY f.daekningsbidrag / f.omsaetning;
