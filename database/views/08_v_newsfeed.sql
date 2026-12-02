-- ====================================================================
-- v_newsfeed
-- Both vacancy posts and seat-wanted posts from the unified posts table.
-- Keeps the exact output columns expected by the API.
-- ====================================================================
USE mess_finder;

CREATE OR REPLACE VIEW v_newsfeed AS
SELECT IF(p.post_type = 'wanted', 'seat_wanted', 'vacancy') AS post_type,
       p.post_id                                            AS post_id,
       p.created_at                                         AS created_at,
       p.mess_id                                            AS mess_id,
       IF(p.post_type = 'vacancy', me.mess_name, u.full_name) AS author_name,
       IF(p.post_type = 'vacancy', me.manager_id, p.student_id) AS author_user_id,
       IF(p.post_type = 'vacancy', me.area_id, p.area_id)   AS area_id,
       l.name                                               AS area_name,
       IF(p.post_type = 'vacancy', me.mess_type, p.mess_type) AS mess_type,
       p.title                                              AS title,
       p.description                                        AS description,
       p.target_date                                        AS date_from,
       p.budget_min                                         AS budget_min,
       p.budget_max                                         AS budget_max,
       p.status                                             AS status,
       (SELECT COUNT(*) FROM post_comments AS pc
         WHERE pc.post_id = p.post_id AND pc.is_deleted = 0) AS comment_count,
       IF(p.post_type = 'vacancy',
          (SELECT COUNT(*) FROM interests AS i WHERE i.post_id = p.post_id),
          0)                                                AS interest_count
FROM posts AS p
LEFT JOIN messes    AS me ON me.mess_id = p.mess_id
LEFT JOIN users     AS u  ON u.user_id  = p.student_id
LEFT JOIN locations AS l  ON l.location_id = IF(p.post_type = 'vacancy', me.area_id, p.area_id)
WHERE p.status <> 'removed';
