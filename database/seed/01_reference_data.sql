-- ====================================================================
-- Mess Finder demo data - Reference data (locations: areas + universities)
-- Areas: location_id 1..9, Universities: location_id 10..18
-- ====================================================================
USE mess_finder;

-- Areas (1..9)
INSERT INTO locations (location_id, location_type, name, city) VALUES
    (1, 'area', 'Mirpur', 'Dhaka'),
    (2, 'area', 'Dhanmondi', 'Dhaka'),
    (3, 'area', 'Mohammadpur', 'Dhaka'),
    (4, 'area', 'Uttara', 'Dhaka'),
    (5, 'area', 'Bashundhara', 'Dhaka'),
    (6, 'area', 'Badda', 'Dhaka'),
    (7, 'area', 'Farmgate', 'Dhaka'),
    (8, 'area', 'Shahbag', 'Dhaka'),
    (9, 'area', 'Aftabnagar', 'Dhaka');

-- Universities (10..18)
INSERT INTO locations (location_id, location_type, name, short_name, parent_area_id, latitude, longitude) VALUES
    (10, 'university', 'Bangladesh University of Engineering and Technology', 'BUET', 8, 23.7265, 90.3926),
    (11, 'university', 'University of Dhaka', 'DU', 8, 23.7336, 90.3925),
    (12, 'university', 'North South University', 'NSU', 5, 23.8150, 90.4252),
    (13, 'university', 'BRAC University', 'BracU', 6, 23.7806, 90.4075),
    (14, 'university', 'East West University', 'EWU', 9, 23.7689, 90.4258),
    (15, 'university', 'United International University', 'UIU', 6, 23.8045, 90.4219),
    (16, 'university', 'Independent University, Bangladesh', 'IUB', 5, 23.8138, 90.4243),
    (17, 'university', 'American International University-Bangladesh', 'AIUB', 4, 23.8280, 90.4190),
    (18, 'university', 'Daffodil International University', 'DIU', 2, 23.7510, 90.3735);
