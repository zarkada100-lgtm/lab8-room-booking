\set ON_ERROR_STOP on
\set VERBOSITY terse
-- Блок перехватывает только ожидаемый тип ошибки. Отсутствие ошибки прерывает скрипт.
DO $$
BEGIN
    BEGIN
        UPDATE rooms SET capacity=0 WHERE id=1;
        RAISE EXCEPTION 'CHECK не сработал';
    EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK CHECK: %', SQLERRM; END;
    BEGIN
        UPDATE bookings SET ends_at=starts_at WHERE id=1;
        RAISE EXCEPTION 'Проверка периода не сработала';
    EXCEPTION WHEN check_violation THEN RAISE NOTICE 'OK период: %', SQLERRM; END;
    BEGIN
        UPDATE bookings SET title=NULL WHERE id=1;
        RAISE EXCEPTION 'NOT NULL не сработал';
    EXCEPTION WHEN not_null_violation THEN RAISE NOTICE 'OK NOT NULL: %', SQLERRM; END;
    BEGIN
        UPDATE users SET email='anna@example.com' WHERE id=2;
        RAISE EXCEPTION 'UNIQUE не сработал';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK UNIQUE: %', SQLERRM; END;
    BEGIN
        UPDATE bookings SET room_id=999 WHERE id=1;
        RAISE EXCEPTION 'Внешний ключ не сработал';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'OK FK: %', SQLERRM; END;
    BEGIN
        INSERT INTO user_profiles VALUES (1,'Второй профиль',NULL);
        RAISE EXCEPTION 'Связь 1:1 нарушена';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK 1:1: %', SQLERRM; END;
    BEGIN
        INSERT INTO booking_tags VALUES (3,1);
        RAISE EXCEPTION 'Повтор тега разрешён';
    EXCEPTION WHEN unique_violation THEN RAISE NOTICE 'OK N:M: %', SQLERRM; END;
    BEGIN
        DELETE FROM rooms WHERE id=1;
        RAISE EXCEPTION 'Удалено помещение с заявкой';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'OK RESTRICT помещения: %', SQLERRM; END;
    BEGIN
        DELETE FROM users WHERE id=1;
        RAISE EXCEPTION 'Удалён пользователь с заявкой';
    EXCEPTION WHEN foreign_key_violation THEN RAISE NOTICE 'OK RESTRICT пользователя: %', SQLERRM; END;
END $$;

BEGIN;
DELETE FROM users WHERE id=3;
DO $$ BEGIN
    IF EXISTS (SELECT FROM user_profiles WHERE user_id=3)
       OR NOT EXISTS (SELECT FROM booking_notes WHERE id=2 AND author_id IS NULL) THEN
        RAISE EXCEPTION 'Ошибка CASCADE профиля или SET NULL автора';
    END IF;
    RAISE NOTICE 'OK CASCADE профиля и SET NULL автора';
END $$;
DELETE FROM bookings WHERE id=1;
DELETE FROM tags WHERE id=2;
DO $$ BEGIN
    IF EXISTS (SELECT FROM booking_notes WHERE booking_id=1)
       OR EXISTS (SELECT FROM booking_tags WHERE booking_id=1 OR tag_id=2) THEN
        RAISE EXCEPTION 'Ошибка CASCADE заметок или связей с тегами';
    END IF;
    RAISE NOTICE 'OK CASCADE заметок и связей с тегами';
END $$;
ROLLBACK;
