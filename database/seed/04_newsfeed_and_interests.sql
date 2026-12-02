-- ====================================================================
-- Mess Finder demo data - Newsfeed (posts), comments and interests
-- Vacancy posts: 1..6, Seat-wanted posts: 7..11
-- ====================================================================
USE mess_finder;

INSERT INTO posts (
    post_id, post_type, mess_id, student_id, title, description, target_date,
    seat_ids, area_id, university_id, budget_min, budget_max, mess_type, status, created_at
) VALUES
    -- Vacancy posts (1..6)
    (1, 'vacancy', 1, NULL, 'Seats available in Mirpur 10 boys mess', 'Two seats are free from 1 December. Water, gas and a quiet study environment.', '2026-12-01', '[5,7,8]', NULL, NULL, NULL, NULL, NULL, 'open', '2026-11-10 12:00:00'),
    (2, 'vacancy', 2, NULL, 'Two seats near DIU in Dhanmondi', 'Meals included. Walking distance from Daffodil International University.', '2026-12-01', '[15,18]', NULL, NULL, NULL, NULL, NULL, 'open', '2026-11-12 11:00:00'),
    (3, 'vacancy', 4, NULL, 'Seats near NSU and IUB', 'Wifi and utility bills are included in the rent. Rooftop access for everyone.', '2026-11-25', '[31,36]', NULL, NULL, NULL, NULL, NULL, 'open', '2026-11-15 15:00:00'),
    (4, 'vacancy', 3, NULL, 'Girls mess in Mohammadpur has seats', 'Safe building with a guard and CCTV. Meals are included.', '2026-12-01', '[23,26]', NULL, NULL, NULL, NULL, NULL, 'open', '2026-11-18 10:00:00'),
    (5, 'vacancy', 5, NULL, 'Seats in Sunrise Ladies Mess, Uttara', 'Seats free from the first of November. Generator and meals included.', '2026-11-01', '[42,44]', NULL, NULL, NULL, NULL, NULL, 'expired', '2026-10-05 10:00:00'),
    (6, 'vacancy', 1, NULL, 'One seat free in room 102', 'A single seat in room 102 is free this month.', '2026-08-05', '[5]', NULL, NULL, NULL, NULL, NULL, 'closed', '2026-07-20 10:00:00'),

    -- Seat-wanted posts (7..11)
    (7,  'wanted', NULL, 28, 'Need a seat near DU from December', 'Second year student. Quiet and tidy. Looking for a boys mess close to Shahbag.', '2026-12-01', NULL, 8, 11, 3000, 4000, 'boys', 'open', '2026-11-14 18:00:00'),
    (8,  'wanted', NULL, 29, 'Looking for a girls mess near BRAC', 'Need a safe girls mess in or around Badda. Meals are a plus.', '2026-12-01', NULL, 6, 13, 3500, 4500, 'girls', 'open', '2026-11-16 20:00:00'),
    (9,  'wanted', NULL, 16, 'Moved out, need a new mess in Mirpur', 'I want to stay close to my previous area. Can pay on the first week of every month.', '2026-11-25', NULL, 1, 11, 3000, 3800, 'boys', 'open', '2026-11-19 21:00:00'),
    (10, 'wanted', NULL, 30, 'Seat needed near NSU', 'Found one now, will update if needed.', '2026-12-05', NULL, 5, 12, 4000, 5000, 'boys', 'closed', '2026-10-20 14:00:00'),
    (11, 'wanted', NULL, 23, 'Girls mess near NSU or Mohammadpur', 'Looking for a seat from the end of November.', '2026-11-30', NULL, 3, 12, 3500, 4500, 'girls', 'open', '2026-11-17 19:00:00');

-- Comments
INSERT INTO post_comments (post_id, user_id, body, created_at, is_deleted) VALUES
    (1, 28, 'Is the seat available from 1 December?', '2026-11-11 19:00:00', 0),
    (1, 2,  'Yes, seat B in room 102 is free from 1 December.', '2026-11-11 19:30:00', 0),
    (3, 30, 'Is wifi included in the rent?', '2026-11-15 20:00:00', 0),
    (3, 5,  'Wifi and utility bills are included.', '2026-11-15 20:20:00', 0),
    (4, 29, 'Are visitors allowed in the mess?', '2026-11-18 21:10:00', 0),
    (4, 4,  'Visitors are allowed in the ground floor lobby until 8 pm.', '2026-11-18 21:40:00', 0),
    (4, 22, 'Duplicate comment, ignore.', '2026-11-18 22:00:00', 1),
    (9, 2,  'We have seats in Mirpur 10. Please check our mess.', '2026-11-20 12:05:00', 0),
    (7, 3,  'Our seats start from 4,500, a little above your budget.', '2026-11-14 19:00:00', 0);

-- Interested list
INSERT INTO interests (student_id, mess_id, post_id, created_at) VALUES
    (28, 1, 1, '2026-11-10 20:00:00'),
    (28, 2, 2, '2026-11-12 16:50:00'),
    (30, 4, 3, '2026-11-15 19:50:00'),
    (30, 2, NULL, '2026-11-14 12:00:00'),
    (16, 1, 1, '2026-11-19 22:00:00'),
    (16, 4, NULL, '2026-11-19 22:10:00'),
    (23, 3, 4, '2026-11-18 20:00:00'),
    (29, 3, 4, '2026-11-18 20:30:00'),
    (29, 5, 5, '2026-10-08 10:00:00');
