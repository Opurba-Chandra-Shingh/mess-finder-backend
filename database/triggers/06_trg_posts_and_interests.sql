-- ====================================================================
-- Triggers of newsfeed: posts, interests, post_comments
-- ====================================================================
USE mess_finder;

DROP TRIGGER IF EXISTS trg_vacancy_posts_before_insert;
DROP TRIGGER IF EXISTS trg_post_seats_before_insert;
DROP TRIGGER IF EXISTS trg_posts_before_insert;
DROP TRIGGER IF EXISTS trg_interests_before_insert;
DROP TRIGGER IF EXISTS trg_interests_after_insert;
DROP TRIGGER IF EXISTS trg_post_comments_before_insert;
DROP TRIGGER IF EXISTS trg_post_comments_after_insert;

DELIMITER $$

CREATE TRIGGER trg_posts_before_insert
BEFORE INSERT ON posts
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    IF NEW.post_type = 'vacancy' THEN
        SELECT status INTO v_status FROM messes WHERE mess_id = NEW.mess_id;
        IF v_status <> 'verified' THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a verified mess can make a post';
        END IF;
    END IF;
END$$


CREATE TRIGGER trg_interests_before_insert
BEFORE INSERT ON interests
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status FROM messes WHERE mess_id = NEW.mess_id;
    IF v_status <> 'verified' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only a verified mess can be marked as Interested';
    END IF;
END$$


CREATE TRIGGER trg_interests_after_insert
AFTER INSERT ON interests
FOR EACH ROW
BEGIN
    DECLARE v_manager_id INT;
    DECLARE v_student    VARCHAR(100);
    DECLARE v_mess_name  VARCHAR(120);

    SELECT manager_id, mess_name INTO v_manager_id, v_mess_name FROM messes WHERE mess_id = NEW.mess_id;
    SELECT full_name INTO v_student FROM users WHERE user_id = NEW.student_id;

    INSERT INTO alerts (alert_type, user_id, body)
    VALUES ('notification', v_manager_id, CONCAT(v_student, ' is interested in ', v_mess_name, '.'));
END$$


CREATE TRIGGER trg_post_comments_before_insert
BEFORE INSERT ON post_comments
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(20);

    SELECT status INTO v_status FROM posts WHERE post_id = NEW.post_id;
    IF v_status IN ('expired', 'removed') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Comments are closed for this post';
    END IF;
END$$


CREATE TRIGGER trg_post_comments_after_insert
AFTER INSERT ON post_comments
FOR EACH ROW
BEGIN
    DECLARE v_owner INT;

    SELECT IF(p.post_type = 'vacancy', me.manager_id, p.student_id)
      INTO v_owner
      FROM posts AS p
      LEFT JOIN messes AS me ON me.mess_id = p.mess_id
     WHERE p.post_id = NEW.post_id;

    IF v_owner IS NOT NULL AND v_owner <> NEW.user_id THEN
        INSERT INTO alerts (alert_type, user_id, body)
        VALUES ('notification', v_owner, CONCAT('New comment on your post: ', LEFT(NEW.body, 80)));
    END IF;
END$$

DELIMITER ;
