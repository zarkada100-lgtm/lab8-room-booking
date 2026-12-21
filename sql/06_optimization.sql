\set ON_ERROR_STOP on
DROP INDEX IF EXISTS idx_bookings_room_start,idx_bookings_status_start,idx_bookings_user_start;

\echo 'Q1 BEFORE'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE room_id=3 ORDER BY starts_at,id;
\echo 'Q2 BEFORE'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE status='cancelled' ORDER BY starts_at,id;
\echo 'Q3 BEFORE'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE user_id=3 ORDER BY starts_at,id;
\echo 'Q4 BEFORE'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings;
\echo 'Q5 BEFORE'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE status='confirmed';

CREATE INDEX idx_bookings_room_start ON bookings(room_id,starts_at,id);
CREATE INDEX idx_bookings_status_start ON bookings(status,starts_at,id);
CREATE INDEX idx_bookings_user_start ON bookings(user_id,starts_at,id);
ANALYZE bookings;

\echo 'Q1 AFTER'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE room_id=3 ORDER BY starts_at,id;
\echo 'Q2 AFTER'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE status='cancelled' ORDER BY starts_at,id;
\echo 'Q3 AFTER'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE user_id=3 ORDER BY starts_at,id;
\echo 'Q4 AFTER'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings;
\echo 'Q5 AFTER'
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM bookings WHERE status='confirmed';

SELECT indexname,pg_size_pretty(pg_relation_size(indexname::regclass)) AS size
FROM pg_indexes WHERE schemaname='public' AND tablename='bookings' ORDER BY indexname;
