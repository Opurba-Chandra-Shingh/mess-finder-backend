-- ====================================================================
-- Triggers of messages (chat)
-- ====================================================================
USE mess_finder;

DROP TRIGGER IF EXISTS trg_messages_before_insert;
DROP TRIGGER IF EXISTS trg_messages_after_insert;

DELIMITER $$

CREATE TRIGGER trg_messages_before_insert
BEFORE INSERT ON messages
FOR EACH ROW
BEGIN
    DECLARE v_manager_id INT;

    SELECT manager_id INTO v_manager_id FROM messes WHERE mess_id = NEW.mess_id;

    IF NEW.sender_id <> NEW.student_id AND NEW.sender_id <> v_manager_id THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sender is not part of this conversation';
    END IF;
END$$


CREATE TRIGGER trg_messages_after_insert
AFTER INSERT ON messages
FOR EACH ROW
BEGIN
    DECLARE v_manager_id INT;
    DECLARE v_receiver   INT;
    DECLARE v_sender     VARCHAR(100);
    DECLARE v_text       VARCHAR(255);

    SELECT manager_id INTO v_manager_id FROM messes WHERE mess_id = NEW.mess_id;

    SET v_receiver = IF(NEW.sender_id = NEW.student_id, v_manager_id, NEW.student_id);
    SELECT full_name INTO v_sender FROM users WHERE user_id = NEW.sender_id;
    SET v_text = CONCAT('New message from ', v_sender, '.');

    IF NOT EXISTS (SELECT 1 FROM alerts
                    WHERE alert_type = 'notification' AND user_id = v_receiver AND is_read = 0 AND body = v_text) THEN
        INSERT INTO alerts (alert_type, user_id, body) VALUES ('notification', v_receiver, v_text);
    END IF;
END$$

DELIMITER ;
