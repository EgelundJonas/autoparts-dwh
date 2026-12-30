WITH priser AS (
    SELECT
        p.vare_key,
        p.listepris_ny,
        p.kostpris_ny,
        t.dato AS gyldig_fra,
        LEAD(t.dato) OVER (
            PARTITION BY p.vare_key
            ORDER BY t.dato
        ) AS naeste
    FROM gold.fact_prisaendring p
    JOIN gold.dim_dato t ON t.dato_key = p.dato_key
),
maaneder AS (
    SELECT maaned, MIN(dato) AS foerste_dag
    FROM gold.dim_dato
    GROUP BY maaned
),
pr_maaned AS (
    SELECT
        v.varegruppe,
        m.maaned,
        SUM(p.listepris_ny) AS listepris,
        SUM(p.kostpris_ny) AS kostpris
    FROM priser p
    JOIN maaneder m
        ON m.foerste_dag >= p.gyldig_fra
        AND m.foerste_dag < COALESCE(p.naeste, DATE '9999-12-31')
    JOIN gold.dim_vare v ON v.vare_key = p.vare_key
    GROUP BY v.varegruppe, m.maaned
),
indeks AS (
    SELECT
        varegruppe,
        maaned,
        100.0 * listepris / FIRST_VALUE(listepris) OVER (
            PARTITION BY varegruppe
            ORDER BY maaned
        ) AS listepris_indeks,
        100.0 * kostpris / FIRST_VALUE(kostpris) OVER (
            PARTITION BY varegruppe
            ORDER BY maaned
        ) AS kostpris_indeks
    FROM pr_maaned
)
SELECT
    varegruppe,
    maaned,
    ROUND(listepris_indeks, 1) AS listepris_indeks,
    ROUND(kostpris_indeks, 1) AS kostpris_indeks,
    ROUND(kostpris_indeks - listepris_indeks, 1) AS kostpres
FROM indeks
ORDER BY varegruppe, maaned;
