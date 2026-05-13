
-- Cycle Silly stored procedures


DELIMITER //

-- LOCATIONS
DROP PROCEDURE IF EXISTS sp_create_location //
CREATE PROCEDURE sp_create_location(
    IN p_city  VARCHAR(100),
    IN p_state CHAR(2)
)
BEGIN
    IF p_city IS NULL OR TRIM(p_city) = ''
       OR p_state IS NULL OR TRIM(p_state) = '' THEN
        SELECT 'Location fields cannot be empty' AS result;
    ELSEIF CHAR_LENGTH(p_state) != 2 THEN
        SELECT 'State must be exactly 2 characters' AS result;
    ELSEIF EXISTS (SELECT 1 FROM Locations WHERE city = p_city AND state = p_state) THEN
        SELECT 'Location already exists' AS result;
    ELSE
        INSERT INTO Locations (city, state) VALUES (p_city, UPPER(p_state));
        SELECT CONCAT('Location created successfully: id=', LAST_INSERT_ID()) AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_delete_location //
CREATE PROCEDURE sp_delete_location(IN p_location_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSE
        -- Cascading FKs handle Trainers, Members, Classes, Registrations
        DELETE FROM Locations WHERE location_id = p_location_id;
        SELECT 'Location deleted successfully' AS result;
    END IF;
END //


-- TRAINERS
DROP PROCEDURE IF EXISTS sp_create_trainer //
CREATE PROCEDURE sp_create_trainer(
    IN p_location_id INT,
    IN p_first_name  VARCHAR(50),
    IN p_last_name   VARCHAR(50),
    IN p_email       VARCHAR(100)
)
BEGIN
    IF p_first_name IS NULL OR TRIM(p_first_name) = ''
       OR p_last_name IS NULL OR TRIM(p_last_name) = ''
       OR p_email IS NULL OR TRIM(p_email) = '' THEN
        SELECT 'Trainer fields cannot be empty' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF EXISTS (SELECT 1 FROM Trainers WHERE email = p_email) THEN
        SELECT 'Email already exists' AS result;
    ELSE
        INSERT INTO Trainers (location_id, first_name, last_name, email)
        VALUES (p_location_id, p_first_name, p_last_name, p_email);
        SELECT CONCAT('Trainer created successfully: id=', LAST_INSERT_ID()) AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_update_trainer //
CREATE PROCEDURE sp_update_trainer(
    IN p_trainer_id  INT,
    IN p_location_id INT,
    IN p_first_name  VARCHAR(50),
    IN p_last_name   VARCHAR(50),
    IN p_email       VARCHAR(100)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Trainers WHERE trainer_id = p_trainer_id) THEN
        SELECT 'Trainer not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF EXISTS (
        SELECT 1 FROM Trainers
        WHERE email = p_email AND trainer_id != p_trainer_id
    ) THEN
        SELECT 'Email already exists' AS result;
    ELSE
        UPDATE Trainers
        SET location_id = p_location_id,
            first_name  = p_first_name,
            last_name   = p_last_name,
            email       = p_email
        WHERE trainer_id = p_trainer_id;
        SELECT 'Trainer updated successfully' AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_delete_trainer //
CREATE PROCEDURE sp_delete_trainer(IN p_trainer_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Trainers WHERE trainer_id = p_trainer_id) THEN
        SELECT 'Trainer not found' AS result;
    ELSE
        DELETE FROM Trainers WHERE trainer_id = p_trainer_id;
        SELECT 'Trainer deleted successfully' AS result;
    END IF;
END //


-- MEMBERS
DROP PROCEDURE IF EXISTS sp_create_member //
CREATE PROCEDURE sp_create_member(
    IN p_location_id  INT,
    IN p_first_name   VARCHAR(50),
    IN p_last_name    VARCHAR(50),
    IN p_email        VARCHAR(100),
    IN p_member_since DATE
)
BEGIN
    IF p_first_name IS NULL OR TRIM(p_first_name) = ''
       OR p_last_name IS NULL OR TRIM(p_last_name) = ''
       OR p_email IS NULL OR TRIM(p_email) = ''
       OR p_member_since IS NULL THEN
        SELECT 'Member fields cannot be empty' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF EXISTS (SELECT 1 FROM Members WHERE email = p_email) THEN
        SELECT 'Email already exists' AS result;
    ELSE
        INSERT INTO Members (location_id, first_name, last_name, email, member_since)
        VALUES (p_location_id, p_first_name, p_last_name, p_email, p_member_since);
        SELECT CONCAT('Member created successfully: id=', LAST_INSERT_ID()) AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_update_member //
CREATE PROCEDURE sp_update_member(
    IN p_member_id    INT,
    IN p_location_id  INT,
    IN p_first_name   VARCHAR(50),
    IN p_last_name    VARCHAR(50),
    IN p_email        VARCHAR(100),
    IN p_member_since DATE
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Members WHERE member_id = p_member_id) THEN
        SELECT 'Member not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF EXISTS (
        SELECT 1 FROM Members
        WHERE email = p_email AND member_id != p_member_id
    ) THEN
        SELECT 'Email already exists' AS result;
    ELSE
        UPDATE Members
        SET location_id  = p_location_id,
            first_name   = p_first_name,
            last_name    = p_last_name,
            email        = p_email,
            member_since = p_member_since
        WHERE member_id = p_member_id;
        SELECT 'Member updated successfully' AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_delete_member //
CREATE PROCEDURE sp_delete_member(IN p_member_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Members WHERE member_id = p_member_id) THEN
        SELECT 'Member not found' AS result;
    ELSE
        DELETE FROM Members WHERE member_id = p_member_id;
        SELECT 'Member deleted successfully' AS result;
    END IF;
END //


-- CLASSES
DROP PROCEDURE IF EXISTS sp_create_class //
CREATE PROCEDURE sp_create_class(
    IN p_location_id INT,
    IN p_trainer_id  INT,
    IN p_class_name  VARCHAR(100)
)
BEGIN
    IF p_class_name IS NULL OR TRIM(p_class_name) = '' THEN
        SELECT 'Class fields cannot be empty' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Trainers WHERE trainer_id = p_trainer_id) THEN
        SELECT 'Trainer not found' AS result;
    ELSEIF NOT EXISTS (
        SELECT 1 FROM Trainers
        WHERE trainer_id = p_trainer_id AND location_id = p_location_id
    ) THEN
        SELECT 'Trainer is not at the specified location' AS result;
    ELSEIF EXISTS (
        SELECT 1 FROM Classes
        WHERE class_name = p_class_name AND location_id = p_location_id
    ) THEN
        SELECT 'Class name already exists at this location' AS result;
    ELSE
        INSERT INTO Classes (location_id, trainer_id, class_name)
        VALUES (p_location_id, p_trainer_id, p_class_name);
        SELECT CONCAT('Class created successfully: id=', LAST_INSERT_ID()) AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_update_class //
CREATE PROCEDURE sp_update_class(
    IN p_class_id    INT,
    IN p_location_id INT,
    IN p_trainer_id  INT,
    IN p_class_name  VARCHAR(100)
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Classes WHERE class_id = p_class_id) THEN
        SELECT 'Class not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Locations WHERE location_id = p_location_id) THEN
        SELECT 'Location not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Trainers WHERE trainer_id = p_trainer_id) THEN
        SELECT 'Trainer not found' AS result;
    ELSEIF NOT EXISTS (
        SELECT 1 FROM Trainers
        WHERE trainer_id = p_trainer_id AND location_id = p_location_id
    ) THEN
        SELECT 'Trainer is not at the specified location' AS result;
    ELSEIF EXISTS (
        SELECT 1 FROM Classes
        WHERE class_name = p_class_name
          AND location_id = p_location_id
          AND class_id != p_class_id
    ) THEN
        SELECT 'Class name already exists at this location' AS result;
    ELSE
        UPDATE Classes
        SET location_id = p_location_id,
            trainer_id  = p_trainer_id,
            class_name  = p_class_name
        WHERE class_id = p_class_id;
        SELECT 'Class updated successfully' AS result;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_delete_class //
CREATE PROCEDURE sp_delete_class(IN p_class_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Classes WHERE class_id = p_class_id) THEN
        SELECT 'Class not found' AS result;
    ELSE
        DELETE FROM Classes WHERE class_id = p_class_id;
        SELECT 'Class deleted successfully' AS result;
    END IF;
END //


-- REGISTRATIONS
DROP PROCEDURE IF EXISTS sp_create_registration //
CREATE PROCEDURE sp_create_registration(
    IN p_class_id  INT,
    IN p_member_id INT
)
BEGIN
    DECLARE class_location_id INT;
    DECLARE member_location_id INT;

    IF NOT EXISTS (SELECT 1 FROM Classes WHERE class_id = p_class_id) THEN
        SELECT 'Class not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Members WHERE member_id = p_member_id) THEN
        SELECT 'Member not found' AS result;
    ELSEIF EXISTS (
        SELECT 1 FROM Registrations
        WHERE class_id = p_class_id AND member_id = p_member_id
    ) THEN
        SELECT 'Registration already exists' AS result;
    ELSE
        SELECT location_id INTO class_location_id FROM Classes WHERE class_id = p_class_id;
        SELECT location_id INTO member_location_id FROM Members WHERE member_id = p_member_id;

        IF class_location_id != member_location_id THEN
            SELECT 'Member and class are at different locations' AS result;
        ELSE
            INSERT INTO Registrations (class_id, member_id) VALUES (p_class_id, p_member_id);
            SELECT CONCAT('Registration created successfully: id=', LAST_INSERT_ID()) AS result;
        END IF;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_update_registration //
CREATE PROCEDURE sp_update_registration(
    IN p_registration_id INT,
    IN p_class_id        INT,
    IN p_member_id       INT
)
BEGIN
    DECLARE class_location_id INT;
    DECLARE member_location_id INT;

    IF NOT EXISTS (SELECT 1 FROM Registrations WHERE registration_id = p_registration_id) THEN
        SELECT 'Registration not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Classes WHERE class_id = p_class_id) THEN
        SELECT 'Class not found' AS result;
    ELSEIF NOT EXISTS (SELECT 1 FROM Members WHERE member_id = p_member_id) THEN
        SELECT 'Member not found' AS result;
    ELSE
        SELECT location_id INTO class_location_id FROM Classes WHERE class_id = p_class_id;
        SELECT location_id INTO member_location_id FROM Members WHERE member_id = p_member_id;

        IF class_location_id != member_location_id THEN
            SELECT 'Member and class are at different locations' AS result;
        ELSE
            UPDATE Registrations
            SET class_id  = p_class_id,
                member_id = p_member_id
            WHERE registration_id = p_registration_id;
            SELECT 'Registration updated successfully' AS result;
        END IF;
    END IF;
END //

DROP PROCEDURE IF EXISTS sp_delete_registration //
CREATE PROCEDURE sp_delete_registration(IN p_registration_id INT)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Registrations WHERE registration_id = p_registration_id) THEN
        SELECT 'Registration not found' AS result;
    ELSE
        DELETE FROM Registrations WHERE registration_id = p_registration_id;
        SELECT 'Registration deleted successfully' AS result;
    END IF;
END //

DELIMITER ;
