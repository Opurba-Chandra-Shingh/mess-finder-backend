-- ====================================================================
-- Mess Finder database - Mess setup (messes, rooms, seats)
-- Merged: messes + facilities + mess_facilities + mess_universities -> messes
--         seats + seat_rent_log -> seats
-- ====================================================================
USE mess_finder;

-- --------------------------------------------------------------------
-- messes: Mess details, one mess per manager
-- --------------------------------------------------------------------
CREATE TABLE messes (
    mess_id             INT NOT NULL AUTO_INCREMENT,
    manager_id          INT NOT NULL,  -- UNIQUE: one manager runs one mess
    area_id             INT NOT NULL,
    mess_name           VARCHAR(120) NOT NULL,
    address             VARCHAR(255) NOT NULL,
    description         TEXT,
    mess_type           ENUM('boys','girls') NOT NULL,
    rules               TEXT,
    established_year    YEAR,
    contact_phone       VARCHAR(20) NOT NULL,
    contact_whatsapp    VARCHAR(20),
    has_meal            BOOLEAN NOT NULL DEFAULT 0,
    meal_cost_monthly   DECIMAL(10,2),
    utility_included    BOOLEAN NOT NULL DEFAULT 0,
    advance_amount      DECIMAL(10,2) NOT NULL DEFAULT 0,
    latitude            DECIMAL(9,6) NOT NULL,
    longitude           DECIMAL(9,6) NOT NULL,
    facilities          JSON NOT NULL DEFAULT (JSON_ARRAY()),           -- array of facility_ids, e.g. [1, 2, 5]
    nearby_universities JSON NOT NULL DEFAULT (JSON_ARRAY()),           -- [{"university_id": 1, "distance_km": 0.7}]
    status              ENUM('pending','verified','suspended','closed') NOT NULL DEFAULT 'pending',
    created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_messes PRIMARY KEY (mess_id),
    CONSTRAINT uq_messes_manager UNIQUE (manager_id),
    FULLTEXT KEY ftx_messes_description (description),
    KEY idx_messes_area_id_mess_type_status (area_id, mess_type, status),
    CONSTRAINT fk_messes_manager FOREIGN KEY (manager_id)
        REFERENCES users (user_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT fk_messes_area FOREIGN KEY (area_id)
        REFERENCES locations (location_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_mess_meal CHECK (has_meal = 1 OR meal_cost_monthly IS NULL),
    CONSTRAINT chk_mess_meal_cost CHECK (meal_cost_monthly IS NULL OR meal_cost_monthly >= 0),
    CONSTRAINT chk_mess_advance CHECK (advance_amount >= 0),
    CONSTRAINT chk_mess_lat CHECK (latitude BETWEEN -90 AND 90),
    CONSTRAINT chk_mess_lng CHECK (longitude BETWEEN -180 AND 180)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Mess details with facilities and nearby universities JSON';

-- --------------------------------------------------------------------
-- rooms: Rooms inside a mess
-- --------------------------------------------------------------------
CREATE TABLE rooms (
    room_id           INT NOT NULL AUTO_INCREMENT,
    mess_id           INT NOT NULL,
    room_no           VARCHAR(10) NOT NULL,
    floor_no          TINYINT,
    has_attached_bath BOOLEAN NOT NULL DEFAULT 0,
    has_balcony       BOOLEAN NOT NULL DEFAULT 0,
    is_active         BOOLEAN NOT NULL DEFAULT 1,  -- 0 = soft delete

    CONSTRAINT pk_rooms PRIMARY KEY (room_id),
    CONSTRAINT uq_room_no UNIQUE (mess_id, room_no),
    CONSTRAINT fk_rooms_mess FOREIGN KEY (mess_id)
        REFERENCES messes (mess_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Rooms inside a mess';

-- --------------------------------------------------------------------
-- seats: Seats inside a room, with rent change history in JSON
-- --------------------------------------------------------------------
CREATE TABLE seats (
    seat_id      INT NOT NULL AUTO_INCREMENT,
    room_id      INT NOT NULL,
    seat_label   VARCHAR(10) NOT NULL,
    monthly_rent DECIMAL(10,2) NOT NULL,
    status       ENUM('available','booked','inactive') NOT NULL DEFAULT 'available',
    rent_history JSON NOT NULL DEFAULT (JSON_ARRAY()),  -- [{"old_rent": ..., "new_rent": ..., "changed_at": "..."}]

    CONSTRAINT pk_seats PRIMARY KEY (seat_id),
    CONSTRAINT uq_seat_label UNIQUE (room_id, seat_label),
    CONSTRAINT fk_seats_room FOREIGN KEY (room_id)
        REFERENCES rooms (room_id)
        ON DELETE RESTRICT ON UPDATE NO ACTION,
    CONSTRAINT chk_seat_rent CHECK (monthly_rent > 0)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COMMENT = 'Seats inside a room with rent history';
