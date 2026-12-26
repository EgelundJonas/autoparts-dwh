WITH t AS (
    SELECT
        'ordrer' AS tabel,
        (SELECT count(*) FROM bronze.ordrer) AS i_bronze,
        (SELECT count(*) FROM silver.ordrer) AS i_silver,
        0 AS afviste,
        (SELECT count(*) - count(DISTINCT ordre_nr)
           FROM bronze.ordrer) AS dubletter
    UNION ALL
    SELECT
        'ordrelinjer',
        (SELECT count(*) FROM bronze.ordrelinjer),
        (SELECT count(*) FROM silver.ordrelinjer),
        (SELECT count(*) FROM silver.afviste_ordrelinjer),
        (SELECT count(*) - count(DISTINCT (ordre_nr, linje_nr))
           FROM bronze.ordrelinjer)
)
SELECT
    *,
    i_bronze - i_silver - afviste - dubletter AS difference
FROM t;