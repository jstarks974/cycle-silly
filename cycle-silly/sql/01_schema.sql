-- ============================================================
-- Cycle Silly database schema
--
-- Five tables:
--   Locations   (city + state — a Cycle Silly gym)
--   Trainers    (instructors, each tied to one location)
--   Members     (customers, each tied to a home location)
--   Classes     (cycling sessions held at a location with a trainer)
--   Registrations (many-to-many between Members and Classes)
--
-- Foreign keys use ON DELETE CASCADE so deleting a location cleans
-- up its dependent rows; the stored procedures rely on this.
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Registrations;
DROP TABLE IF EXISTS Classes;
DROP TABLE IF EXISTS Members;
DROP TABLE IF EXISTS Trainers;
DROP TABLE IF EXISTS Locations;

SET FOREIGN_KEY_CHECKS = 1;

-- Locations
CREATE TABLE Locations (
    location_id  INT          NOT NULL AUTO_INCREMENT,
    city         VARCHAR(100) NOT NULL,
    state        CHAR(2)      NOT NULL,
    PRIMARY KEY (location_id),
    UNIQUE KEY uq_locations_city_state (city, state)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Trainers
CREATE TABLE Trainers (
    trainer_id   INT          NOT NULL AUTO_INCREMENT,
    location_id  INT          NOT NULL,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    email        VARCHAR(100) NOT NULL,
    PRIMARY KEY (trainer_id),
    UNIQUE KEY uq_trainers_email (email),
    CONSTRAINT fk_trainers_location
        FOREIGN KEY (location_id) REFERENCES Locations (location_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Members
CREATE TABLE Members (
    member_id     INT          NOT NULL AUTO_INCREMENT,
    location_id   INT          NOT NULL,
    first_name    VARCHAR(50)  NOT NULL,
    last_name     VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL,
    member_since  DATE         NOT NULL,
    PRIMARY KEY (member_id),
    UNIQUE KEY uq_members_email (email),
    CONSTRAINT fk_members_location
        FOREIGN KEY (location_id) REFERENCES Locations (location_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Classes
CREATE TABLE Classes (
    class_id     INT          NOT NULL AUTO_INCREMENT,
    location_id  INT          NOT NULL,
    trainer_id   INT          NOT NULL,
    class_name   VARCHAR(100) NOT NULL,
    PRIMARY KEY (class_id),
    UNIQUE KEY uq_classes_name_location (class_name, location_id),
    CONSTRAINT fk_classes_location
        FOREIGN KEY (location_id) REFERENCES Locations (location_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_classes_trainer
        FOREIGN KEY (trainer_id) REFERENCES Trainers (trainer_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Registrations (M:N between Members and Classes)
CREATE TABLE Registrations (
    registration_id INT NOT NULL AUTO_INCREMENT,
    member_id       INT NOT NULL,
    class_id        INT NOT NULL,
    PRIMARY KEY (registration_id),
    UNIQUE KEY uq_registration_member_class (member_id, class_id),
    CONSTRAINT fk_registrations_member
        FOREIGN KEY (member_id) REFERENCES Members (member_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_registrations_class
        FOREIGN KEY (class_id) REFERENCES Classes (class_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
