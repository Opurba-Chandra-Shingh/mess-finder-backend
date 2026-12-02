-- ====================================================================
-- sp_create_vacancy_post
-- A manager posts free seats on the newsfeed (seat_ids stored as JSON).
-- ====================================================================
USE mess_finder;

DROP PROCEDURE IF EXISTS sp_create_vacancy_post;

DELIMITER $$
CREATE PROCEDURE sp_create_vacancy_post (
    IN  p_manager_id      INT,
    IN  p_title           VARCHAR(150),
    IN  p_description     TEXT,
    IN  p_available_from  DATE,
    IN  p_seat_ids        JSON,
    OUT p_post_id         INT
)
BEGIN
    DECLARE v_mess_id    INT;
    DECLARE v_bad_seats  INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_seat_ids IS NULL OR JSON_LENGTH(p_seat_ids) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Choose at least one seat for the post';
    END IF;

    SELECT mess_id INTO v_mess_id FROM messes WHERE manager_id = p_manager_id;
    IF v_mess_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Create your mess before posting';
    END IF;

    -- verify every seat exists, belongs to this mess, and is available
    SELECT COUNT(*)
      INTO v_bad_seats
      FROM JSON_TABLE(p_seat_ids, '$[*]' COLUMNS (seat_id INT PATH '$')) AS jt
      LEFT JOIN seats AS s ON s.seat_id = jt.seat_id
      LEFT JOIN rooms AS r ON r.room_id = s.room_id
     WHERE s.seat_id IS NULL
        OR r.mess_id <> v_mess_id
        OR r.is_active = 0
        OR s.status <> 'available';

    IF v_bad_seats > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Every seat must be an available seat of your mess';
    END IF;

    START TRANSACTION;

    INSERT INTO posts (post_type, mess_id, title, description, target_date, seat_ids)
    VALUES ('vacancy', v_mess_id, p_title, p_description, p_available_from, p_seat_ids);

    SET p_post_id = LAST_INSERT_ID();

    COMMIT;
END$$
DELIMITER ;
