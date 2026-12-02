-- ====================================================================
-- Triggers of seats
--   * BEFORE UPDATE: refuse freeing/deactivating a booked seat with active member;
--                    append rent change to rent_history JSON
--   * AFTER UPDATE: close vacancy posts that have no available seat left
-- ====================================================================
USE mess_finder;

DROP TRIGGER IF EXISTS trg_seats_before_update;
DROP TRIGGER IF EXISTS trg_seats_after_update;

DELIMITER $$

CREATE TRIGGER trg_seats_before_update
BEFORE UPDATE ON seats
FOR EACH ROW
BEGIN
    IF OLD.status = 'booked' AND NEW.status IN ('available', 'inactive') THEN
        IF EXISTS (SELECT 1 FROM mess_members WHERE seat_id = NEW.seat_id AND status = 'active') THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This seat has an active member';
        END IF;
    END IF;

    IF OLD.monthly_rent <> NEW.monthly_rent THEN
        SET NEW.rent_history = JSON_ARRAY_APPEND(
            COALESCE(OLD.rent_history, JSON_ARRAY()),
            '$',
            JSON_OBJECT(
                'old_rent', OLD.monthly_rent,
                'new_rent', NEW.monthly_rent,
                'changed_at', DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s')
            )
        );
    END IF;
END$$


CREATE TRIGGER trg_seats_after_update
AFTER UPDATE ON seats
FOR EACH ROW
BEGIN
    IF OLD.status = 'available' AND NEW.status <> 'available' THEN
        UPDATE posts AS p
           SET p.status = 'closed'
         WHERE p.post_type = 'vacancy'
           AND p.status = 'open'
           AND JSON_CONTAINS(p.seat_ids, CAST(NEW.seat_id AS JSON))
           AND NOT EXISTS (
               SELECT 1
                 FROM JSON_TABLE(p.seat_ids, '$[*]' COLUMNS (seat_id INT PATH '$')) AS jt
                 JOIN seats AS s2 ON s2.seat_id = jt.seat_id
                WHERE s2.status = 'available'
           );
    END IF;
END$$

DELIMITER ;
