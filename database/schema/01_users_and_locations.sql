-- ====================================================================
-- Mess Finder database - Locations and Users (2NF, 15-table design)
-- Tables: locations, users
-- Merged: areas + universities -> locations
--         users + student_profiles + manager_profiles -> users
-- ====================================================================
USE mess_finder;

-- --------------------------------------------------------------------
-- locations: Areas and Universities in one table
-- --------------------------------------------------------------------
CREATE TABLE locations (
    location_id    INT NOT NULL AUTO_INCREMENT,
    location_type  ENUM('area','university') NOT NULL,
    name           VARCHAR(150) NOT NULL,
    short_name     VARCHAR(20),
    city           VARCHAR(50) NOT NULL DEFAULT 'Dhaka',
    parent_area_id INT,  -- set for universities (points to an area row)
    latitude       DECIMAL(9,6),
    longitude      DECIMAL(9,6),

    CONSTRAINT pk_locations PRIMARY KEY (location_id),
    CONSTRAINT uq_locations_type_name UNIQUE (location_type, name),
    CONSTRAINT fk_locations_parent_area FOREIGN KEY (parent_area_id)
        REFERENCES locations (location_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_loc_lat CHECK (latitude IS NULL OR latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_loc_lng CHECK (longitude IS NULL OR longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_loc_uni_fields CHECK (
        location_type = 'area' OR (parent_area_id IS NOT NULL AND latitude IS NOT NULL AND longitude IS NOT NULL)
    )
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'City areas and universities';

-- --------------------------------------------------------------------
-- users: All accounts (student, manager, admin) with profile columns
-- --------------------------------------------------------------------
CREATE TABLE users (
    user_id       INT NOT NULL AUTO_INCREMENT,
    full_name     VARCHAR(100) NOT NULL,
    email         VARCHAR(120) NOT NULL,
    phone         VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role          ENUM('student','manager','admin') NOT NULL,
    is_active     BOOLEAN NOT NULL DEFAULT 1,  -- 0 = blocked (soft delete)
    created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Student profile columns (NULL for manager/admin)
    university_id INT,
    student_roll  VARCHAR(30),
    department    VARCHAR(80),
    gender        ENUM('male','female'),

    -- Manager profile columns (NULL for student/admin)
    nid_no        VARCHAR(20),
    address       VARCHAR(255),
    is_verified   BOOLEAN NOT NULL DEFAULT 0,  -- admin verifies managers

    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT uq_users_phone UNIQUE (phone),
    CONSTRAINT uq_users_nid_no UNIQUE (nid_no),
    CONSTRAINT fk_users_university FOREIGN KEY (university_id)
        REFERENCES locations (location_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'All accounts with student and manager profile fields';
