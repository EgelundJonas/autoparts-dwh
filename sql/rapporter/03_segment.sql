SELECT
    d.region,
    d.kundegruppe,
    SUM(f.omsaetning) AS omsaetning,
    ROUND(100.0 * SUM(f.daekningsbidrag) / SUM(f.omsaetning), 1) AS daekningsgrad_pct
FROM gold.fact_ordrelinje f
JOIN gold.dim_vaerksted d ON d.vaerksted_key = f.vaerksted_key
GROUP BY d.region, d.kundegruppe
ORDER BY d.region, d.kundegruppe;