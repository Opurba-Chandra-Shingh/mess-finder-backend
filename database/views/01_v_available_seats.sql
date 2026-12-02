-- ====================================================================
-- v_available_seats
-- Free seats of verified messes, with the room, mess and area details.
-- ====================================================================
USE mess_finder;

CREATE OR REPLACE VIEW v_available_seats AS
SELECT s.seat_id,
       s.seat_label,
       s.monthly_rent,
       r.room_id,
       r.room_no,
       r.floor_no,
       r.has_attached_bath,
       r.has_balcony,
       me.mess_id,
       me.mess_name,
       me.mess_type,
       l.location_id AS area_id,
       l.name        AS area_name
FROM seats AS s
JOIN rooms     AS r  ON r.room_id     = s.room_id
JOIN messes    AS me ON me.mess_id    = r.mess_id
JOIN locations AS l  ON l.location_id = me.area_id AND l.location_type = 'area'
WHERE s.status = 'available'
  AND r.is_active = 1
  AND me.status = 'verified';
