SELECT
    v.varegruppe,
    t.maaned,
    SUM(f.omsaetning) AS omsaetning,
    ROUND(100.0 * SUM(f.daekningsbidrag) / SUM(f.omsaetning), 1) AS daekningsgrad_pct
FROM gold.fact_ordrelinje f
JOIN gold.dim_vare v ON v.vare_key = f.vare_key
JOIN gold.dim_dato t ON t.dato_key = f.dato_key
GROUP BY v.varegruppe, t.maaned
ORDER BY v.varegruppe, t.maaned;