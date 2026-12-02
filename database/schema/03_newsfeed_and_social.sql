-- ====================================================================
-- Mess Finder database - Newsfeed and social (posts, post_comments, interests)
-- Merged: vacancy_posts + post_seats + seat_wanted_posts -> posts
-- ====================================================================
USE mess_finder;

-- --------------------------------------------------------------------
-- posts: Both vacancy posts (manager) and seat-wanted posts (student)
-- --------------------------------------------------------------------
CREATE TABLE posts (
    post_id       INT NOT NULL AUTO_INCREMENT,
    post_type     ENUM('vacancy','wanted') NOT NULL,
    mess_id       INT,  -- set for vacancy posts
    student_id    INT,  -- set for wanted posts
    title         VARCHAR(150) NOT NULL,
    description   TEXT,
    target_date   DATE NOT NULL,  -- available_from (vacancy) or needed_from (wanted)
    seat_ids      JSON,           -- array of seat_ids advertised in vacancy posts
    area_id       INT,            -- preferred area (wanted)
    university_id INT,            -- preferred university (wanted)
    budget_min    DECIMAL(10,2),
    budget_max    DECIMAL(10,2),
    mess_type     ENUM('boys','girls'),
    status        ENUM('open','closed','expired','removed') NOT NULL DEFAULT 'open',
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_posts PRIMARY KEY (post_id),
    KEY idx_posts_type_status_created (post_type, status, created_at),
    CONSTRAINT fk_posts_mess FOREIGN KEY (mess_id)
        REFERENCES messes (mess_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_posts_student FOREIGN KEY (student_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_posts_area FOREIGN KEY (area_id)
        REFERENCES locations (location_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_posts_university FOREIGN KEY (university_id)
        REFERENCES locations (location_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_post_owner CHECK (
        (post_type = 'vacancy' AND mess_id IS NOT NULL AND student_id IS NULL) OR
        (post_type = 'wanted'  AND student_id IS NOT NULL AND mess_id IS NULL AND mess_type IS NOT NULL)
    ),
    CONSTRAINT chk_budget CHECK (budget_min IS NULL OR budget_max IS NULL OR budget_min <= budget_max)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Vacancy posts and seat-wanted posts';

-- --------------------------------------------------------------------
-- post_comments: Comments on any newsfeed post
-- --------------------------------------------------------------------
CREATE TABLE post_comments (
    comment_id INT NOT NULL AUTO_INCREMENT,
    post_id    INT NOT NULL,
    user_id    INT NOT NULL,
    body       VARCHAR(500) NOT NULL,
    is_deleted BOOLEAN NOT NULL DEFAULT 0,  -- 1 = soft delete
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_post_comments PRIMARY KEY (comment_id),
    KEY idx_post_comments_post_created (post_id, created_at),
    CONSTRAINT fk_post_comments_post FOREIGN KEY (post_id)
        REFERENCES posts (post_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_post_comments_user FOREIGN KEY (user_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Comments on newsfeed posts';

-- --------------------------------------------------------------------
-- interests: Messes a student marked as Interested
-- --------------------------------------------------------------------
CREATE TABLE interests (
    student_id INT NOT NULL,
    mess_id    INT NOT NULL,
    post_id    INT,  -- vacancy post the student pressed Interested on (optional)
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_interests PRIMARY KEY (student_id, mess_id),
    CONSTRAINT fk_interests_student FOREIGN KEY (student_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_interests_mess FOREIGN KEY (mess_id)
        REFERENCES messes (mess_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_interests_post FOREIGN KEY (post_id)
        REFERENCES posts (post_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Messes a student marked as Interested';
