\set ON_ERROR_STOP on
\echo 'Заявки и связанные записи'
BEGIN;
-- POST /api/users и POST /api/rooms
INSERT INTO users (name,email) VALUES ('Тестовый организатор','temporary@example.com') RETURNING id AS organizer_id \gset
INSERT INTO rooms (name,description,capacity,floor) VALUES ('Учебный зал','Проектор',18,2) RETURNING id AS new_room_id \gset

-- POST /api/bookings. В приложении перед вставкой проверяется пересечение периодов.
INSERT INTO bookings (room_id,user_id,title,starts_at,ends_at)
VALUES (:new_room_id,:organizer_id,'Проверка CRUD','2027-01-14 09:00','2027-01-14 11:00')
RETURNING id AS new_booking_id \gset
INSERT INTO booking_tags VALUES (:new_booking_id,1);

-- GET /api/bookings?status=new&room_id=...&q=...
SELECT * FROM bookings
WHERE status='new' AND room_id=:new_room_id AND title ILIKE '%CRUD%'
ORDER BY starts_at,id;

-- GET /api/bookings/{id}. Пользователь может отсутствовать.
SELECT b.id,b.title,r.name AS room,u.name AS organizer,b.starts_at,b.ends_at,b.status
FROM bookings b JOIN rooms r ON r.id=b.room_id
LEFT JOIN users u ON u.id=b.user_id
WHERE b.id=:new_booking_id;

-- GET /api/rooms и GET /api/rooms/{id}
SELECT * FROM rooms ORDER BY id;
SELECT * FROM rooms WHERE id=:new_room_id;

-- Свободные помещения на полуоткрытый интервал [начало, конец).
SELECT r.id,r.name FROM rooms r
WHERE NOT EXISTS (
    SELECT 1 FROM bookings b
    WHERE b.room_id=r.id AND b.status<>'cancelled'
      AND b.starts_at < timestamp '2027-01-12 11:00'
      AND b.ends_at > timestamp '2027-01-12 10:00'
);

-- GET /api/rooms/{id}/bookings
SELECT * FROM bookings WHERE room_id=:new_room_id ORDER BY starts_at,id;
-- GET /api/users и GET /api/users/{id}
SELECT * FROM users ORDER BY id;
SELECT * FROM users WHERE id=:organizer_id;

-- Выборка N:M по тегу «Учёба».
SELECT b.id,b.title,t.name AS tag FROM bookings b
JOIN booking_tags bt ON bt.booking_id=b.id JOIN tags t ON t.id=bt.tag_id
WHERE t.name='Учёба' ORDER BY b.id;

-- PUT задаёт все поля ресурса, PATCH меняет отдельные.
UPDATE bookings SET room_id=:new_room_id,user_id=:organizer_id,title='Обновлённая заявка',
    starts_at='2027-01-14 09:00',ends_at='2027-01-14 11:00',status='confirmed'
WHERE id=:new_booking_id RETURNING *;
UPDATE bookings SET status='cancelled' WHERE id=:new_booking_id RETURNING id,status;

UPDATE rooms SET name='Учебный зал 2',description='Проектор и доска',capacity=20,floor=2
WHERE id=:new_room_id RETURNING *;
UPDATE rooms SET capacity=22 WHERE id=:new_room_id RETURNING id,capacity;

UPDATE users SET name='Организатор семинара',email='seminar@example.com',role='organizer'
WHERE id=:organizer_id RETURNING *;
UPDATE users SET role='admin' WHERE id=:organizer_id RETURNING id,role;

-- DELETE /api/bookings/{id}, затем DELETE /api/rooms/{id} и /api/users/{id}.
DELETE FROM bookings WHERE id=:new_booking_id RETURNING id,title;
DELETE FROM rooms WHERE id=:new_room_id RETURNING id,name;
DELETE FROM users WHERE id=:organizer_id RETURNING id,name;
ROLLBACK;

-- Домашняя доработка. Отчёт по помещениям с GROUP BY.
CREATE OR REPLACE VIEW room_booking_report AS
SELECT r.id AS room_id,r.name,
       count(b.id) AS total,
       count(b.id) FILTER (WHERE b.status='confirmed') AS confirmed
FROM rooms r LEFT JOIN bookings b ON b.room_id=r.id
GROUP BY r.id,r.name;
SELECT * FROM room_booking_report ORDER BY room_id;
