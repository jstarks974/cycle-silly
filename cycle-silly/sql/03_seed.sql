
-- Seed data for the Cycle Silly demo.


DELIMITER //

DROP PROCEDURE IF EXISTS sp_load_sillydb //
CREATE PROCEDURE sp_load_sillydb()
BEGIN
    SET FOREIGN_KEY_CHECKS = 0;

    TRUNCATE TABLE Registrations;
    TRUNCATE TABLE Classes;
    TRUNCATE TABLE Members;
    TRUNCATE TABLE Trainers;
    TRUNCATE TABLE Locations;

    SET FOREIGN_KEY_CHECKS = 1;

    -- Locations
    INSERT INTO Locations (city, state) VALUES
        ('Portland',      'OR'),
        ('Seattle',       'WA'),
        ('Austin',        'TX'),
        ('Brooklyn',      'NY'),
        ('San Francisco', 'CA');

    -- Trainers (two per location)
    INSERT INTO Trainers (location_id, first_name, last_name, email) VALUES
        (1, 'Ada',    'Chen',     'ada.chen@cyclesilly.example'),
        (1, 'Marcus', 'Reed',     'marcus.reed@cyclesilly.example'),
        (2, 'Priya',  'Kapoor',   'priya.kapoor@cyclesilly.example'),
        (2, 'Diego',  'Martinez', 'diego.martinez@cyclesilly.example'),
        (3, 'Sasha',  'Brown',    'sasha.brown@cyclesilly.example'),
        (3, 'Jordan', 'Park',     'jordan.park@cyclesilly.example'),
        (4, 'Nia',    'Williams', 'nia.williams@cyclesilly.example'),
        (4, 'Theo',   'Bauer',    'theo.bauer@cyclesilly.example'),
        (5, 'Mei',    'Sato',     'mei.sato@cyclesilly.example'),
        (5, 'Owen',   'Reyes',    'owen.reyes@cyclesilly.example');

    -- Members (two per location)
    INSERT INTO Members (location_id, first_name, last_name, email, member_since) VALUES
        (1, 'Avery',  'Singh',    'avery.singh@example.com',    '2023-02-14'),
        (1, 'Logan',  'Patel',    'logan.patel@example.com',    '2023-07-01'),
        (2, 'Quinn',  'Nguyen',   'quinn.nguyen@example.com',   '2022-11-20'),
        (2, 'Riley',  'Larsen',   'riley.larsen@example.com',   '2024-01-05'),
        (3, 'Harper', 'Cole',     'harper.cole@example.com',    '2023-05-09'),
        (3, 'Sam',    'Okafor',   'sam.okafor@example.com',     '2024-03-12'),
        (4, 'Devon',  'Wright',   'devon.wright@example.com',   '2022-09-22'),
        (4, 'Mira',   'Klein',    'mira.klein@example.com',     '2023-12-30'),
        (5, 'Casey',  'Tanaka',   'casey.tanaka@example.com',   '2024-04-18'),
        (5, 'Rowan',  'Schmidt',  'rowan.schmidt@example.com',  '2023-08-08');

    -- Classes
    INSERT INTO Classes (location_id, trainer_id, class_name) VALUES
        (1, 1,  'Sunrise Sprints'),
        (1, 2,  'Hill Climber'),
        (2, 3,  'Rainy Day Rhythm'),
        (2, 4,  'Power Hour'),
        (3, 5,  'Cowboy Cardio'),
        (3, 6,  'Sunset Spin'),
        (4, 7,  'Borough Beats'),
        (4, 8,  'Bridge Burner'),
        (5, 9,  'Bay Cruiser'),
        (5, 10, 'Fog Buster');

    -- Registrations (members register at their home location's classes)
    INSERT INTO Registrations (member_id, class_id) VALUES
        (1,  1), (1,  2),
        (2,  2),
        (3,  3), (3,  4),
        (4,  3),
        (5,  5), (5,  6),
        (6,  6),
        (7,  7), (7,  8),
        (8,  8),
        (9,  9), (9, 10),
        (10, 9);
END //

DELIMITER ;

-- Load seed data on first run
CALL sp_load_sillydb();
