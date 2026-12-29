WITH pr_vaerksted AS (
    SELECT
        d.kundegruppe,
        d.vaerksted_nr,
        ROUND(100.0 * (1 - SUM(f.omsaetning) / SUM(f.listepris * f.antal)), 1) AS rabat_pct
    FROM gold.fact_ordrelinje f
    JOIN gold.dim_vaerksted d ON d.vaerksted_key = f.vaerksted_key
    GROUP BY d.kundegruppe, d.vaerksted_nr
),
pr_gruppe AS (
    SELECT
        d.kundegruppe,
        ROUND(100.0 * (1 - SUM(f.omsaetning) / SUM(f.listepris * f.antal)), 1) AS rabat_pct
    FROM gold.fact_ordrelinje f
    JOIN gold.dim_vaerksted d ON d.vaerksted_key = f.vaerksted_key
    GROUP BY d.kundegruppe
)
SELECT
    p.kundegruppe,
    p.vaerksted_nr,
    p.rabat_pct,
    g.rabat_pct AS gruppe_pct,
    ROUND(p.rabat_pct - g.rabat_pct, 1) AS forskel
FROM pr_vaerksted p
JOIN pr_gruppe g ON g.kundegruppe = p.kundegruppe
ORDER BY forskel DESC;