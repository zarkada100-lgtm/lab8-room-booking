\set ON_ERROR_STOP on
BEGIN;
-- Перед повторным запуском удаляются только добавленные этим скриптом заявки.
DELETE FROM bookings WHERE title LIKE 'Замер №%';
INSERT INTO bookings (room_id,user_id,title,starts_at,ends_at,status)
SELECT CASE WHEN i % 100 = 0 THEN 3 WHEN i % 2 = 0 THEN 2 ELSE 1 END,
       CASE WHEN i % 50 = 0 THEN 3 ELSE 1 END,
       'Замер №' || i,
       timestamp '2027-02-01' + i * interval '1 hour',
       timestamp '2027-02-01' + i * interval '1 hour' + interval '30 minutes',
       CASE WHEN i % 97 = 0 THEN 'cancelled' WHEN i % 5 = 0 THEN 'new' ELSE 'confirmed' END
FROM generate_series(1,100000) AS i;
COMMIT;
ANALYZE bookings;
SELECT count(*) AS bookings_total FROM bookings;
