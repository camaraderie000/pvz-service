SELECT p.id, p.city, x.recs
FROM pvz p
         LEFT JOIN LATERAL (
    SELECT json_agg(json_build_object('id', r.id, 'status', r.status, 'products', pr.prods)
        ORDER BY r.date_time) AS recs
    FROM receptions r
             LEFT JOIN LATERAL (
        SELECT json_agg(json_build_object('id', q.id, 'type', q.type) ORDER BY q.seq) AS prods
        FROM products q WHERE q.reception_id = r.id
            ) pr ON true
    WHERE r.pvz_id = p.id
        ) x ON true
ORDER BY p.registration_date DESC, p.id
    LIMIT 10;
