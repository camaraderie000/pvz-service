INSERT INTO pvz(id, registration_date, city)
SELECT gen_random_uuid(),
       now() - make_interval(days => (random() * 365)::int),
       (ARRAY['Москва','Санкт-Петербург','Казань'])[1 + floor(random() * 3)::int]
FROM generate_series(1, 100000);

INSERT INTO receptions(id, date_time, pvz_id, status)
SELECT gen_random_uuid(), p.registration_date + make_interval(hours => g * 24), p.id,
       CASE WHEN g = 5 AND random() < 0.2 THEN 'in_progress' ELSE 'close' END
FROM pvz p, generate_series(1, 5) g;

INSERT INTO products(id, date_time, type, reception_id)
SELECT gen_random_uuid(), r.date_time,
       (ARRAY['электроника','одежда','обувь'])[1 + floor(random() * 3)::int], r.id
FROM receptions r
    CROSS JOIN LATERAL generate_series(1, 1 + floor(random() * 3)::int);

ANALYZE;