WITH priser AS (
    SELECT
        p.vare_key,
        t.dato,
        p.listepris_ny,
        LAG(p.listepris_ny) OVER (
            PARTITION BY p.vare_key
            ORDER BY t.dato
        ) AS listepris_foer
    FROM gold.fact_prisaendring p
    JOIN gold.dim_dato t ON t.dato_key = p.dato_key
),
aendringer AS (
    SELECT
        vare_key,
        dato,
        ROUND(100.0 * (listepris_ny / listepris_foer - 1), 0) AS aendring_pct
    FROM priser
    WHERE listepris_ny <> listepris_foer
),
salg AS (
    SELECT
        f.vare_key,
        t.dato,
        f.antal,
        f.omsaetning
    FROM gold.fact_ordrelinje f
    JOIN gold.dim_dato t ON t.dato_key = f.dato_key
),
foer_efter AS (
    SELECT
        a.aendring_pct,
        COUNT(DISTINCT (a.vare_key, a.dato)) AS prisaendringer,
        SUM(s.antal) FILTER (WHERE s.dato < a.dato) AS antal_foer,
        SUM(s.antal) FILTER (WHERE s.dato >= a.dato) AS antal_efter,
        SUM(s.omsaetning) FILTER (WHERE s.dato < a.dato) AS omsaetning_foer,
        SUM(s.omsaetning) FILTER (WHERE s.dato >= a.dato) AS omsaetning_efter
    FROM aendringer a
    LEFT JOIN salg s
        ON s.vare_key = a.vare_key
        AND s.dato BETWEEN a.dato - 30 AND a.dato + 29
    GROUP BY a.aendring_pct
)
SELECT
    aendring_pct,
    prisaendringer,
    antal_foer,
    antal_efter,
    ROUND(100.0 * (antal_efter / antal_foer - 1), 1) AS antal_pct,
    omsaetning_foer,
    omsaetning_efter,
    ROUND(100.0 * (omsaetning_efter / omsaetning_foer - 1), 1) AS omsaetning_pct
FROM foer_efter
ORDER BY aendring_pct;
