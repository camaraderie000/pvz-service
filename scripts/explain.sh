#!/usr/bin/env bash
set -euo pipefail
DB=${DATABASE_URL:-postgresql://pvz:pvz@localhost:5432/pvz}
mode=${1:-after}
RID=$(psql "$DB" -Atc "SELECT id FROM receptions OFFSET 12345 LIMIT 1")
drop=""
[ "$mode" = before ] && drop="DROP INDEX products_reception_seq, receptions_pvz_date;"

psql "$DB" -X <<SQL
BEGIN;
$drop
\echo '--- LIFO'
EXPLAIN (ANALYZE, BUFFERS)
  SELECT id FROM products WHERE reception_id = '$RID' ORDER BY seq DESC LIMIT 1;
\echo '--- список ПВЗ с фильтром по датам'
EXPLAIN (ANALYZE, BUFFERS)
  SELECT p.id FROM pvz p
  WHERE EXISTS (SELECT 1 FROM receptions r WHERE r.pvz_id = p.id
                AND r.date_time BETWEEN now() - interval '30 days' AND now())
  ORDER BY p.registration_date DESC, p.id LIMIT 10;
\echo '--- товары страницы'
EXPLAIN (ANALYZE, BUFFERS)
  SELECT id FROM products
  WHERE reception_id IN (SELECT id FROM receptions LIMIT 30) ORDER BY reception_id, seq;
\echo '--- гейдж открытых приёмок'
EXPLAIN (ANALYZE, BUFFERS) SELECT count(*) FROM receptions WHERE status = 'in_progress';
ROLLBACK;
SQL
