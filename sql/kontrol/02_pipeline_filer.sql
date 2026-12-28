INSERT INTO kontrol.pipeline_kontrol (lag, filnavn, raekkefoelge)
VALUES
    ('bronze', '01_varer.sql', 101),
    ('bronze', '02_vaerksteder.sql', 102),
    ('bronze', '03_prisaendringer.sql', 103),
    ('bronze', '04_ordrer.sql', 104),
    ('bronze', '05_ordrelinjer.sql', 105),
    ('silver', '01_varer.sql', 201),
    ('silver', '02_vaerksteder.sql', 202),
    ('silver', '03_prisaendringer.sql', 203),
    ('silver', '04_ordrer.sql', 204),
    ('silver', '05_ordrelinjer.sql', 205),
    ('gold', '01_dim_vare.sql', 301),
    ('gold', '02_dim_dato.sql', 302),
    ('gold', '03_dim_vaerksted.sql', 303),
    ('gold', '04_fact_ordrelinje.sql', 304),
    ('gold', '05_fact_prisaendring.sql', 305)
ON CONFLICT DO NOTHING;