-- ============================================================
-- AIRLINE RESERVATION AND FLIGHT MANAGEMENT SYSTEM
-- DBMS Project - Phases 1 to 4 (complete script for MySQL Workbench)
-- Student: Vanshika Bedha | Roll No: 2510993199 | Group: G-14
--
-- HOW TO RUN: open this file in MySQL Workbench and click the
-- lightning-bolt (Execute All) button. It rebuilds the database
-- airline_db from scratch (DROP DATABASE below), so do not run it
-- on a database you want to keep. Tested on MySQL 8.0.
--
-- CONTENTS
--   Phase 1  Case study (no SQL)
--   Phase 2  ER model and relational design (no SQL of its own;
--            the 15 tables designed there are created in Phase 3)
--   Phase 3  Normalization, CREATE TABLE, INSERT, verification queries
--   Phase 4  Support tables, 2 functions, 2 procedures,
--            2 cursor programs, 2 triggers, demonstration
-- ============================================================


-- ============================================================
-- PHASE 1 AND PHASE 2 - DESIGN SUMMARY (documentation only)
-- ============================================================

-- Phase 1: case study of the Airline Reservation and Flight Management System.
-- Phase 2: ER model converted to 15 relations:
--   Airline, Airport, Route, Aircraft, Flight, Passenger, Booking,
--   Booking_Passenger, Ticket, Payment, Seat, Passenger_Seat_Assignment,
--   Baggage, Crew_Member, Crew_Assignment
-- Relationships R1-R13 are implemented as the foreign keys in Phase 3.
-- Many-to-many links: Booking_Passenger, Passenger_Seat_Assignment, Crew_Assignment.

-- ============================================================
-- PHASE 3 - CREATE DATABASE AND TABLES (BCNF)
-- ============================================================

DROP DATABASE IF EXISTS airline_db;
CREATE DATABASE airline_db;
USE airline_db;

CREATE TABLE Airline (
  Airline_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Airline_Name   VARCHAR(100) NOT NULL,
  IATA_Code      CHAR(2) UNIQUE,
  Country        VARCHAR(60),
  Contact_Email  VARCHAR(150)
);

CREATE TABLE Airport (
  Airport_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Airport_Code   CHAR(3) NOT NULL UNIQUE,
  Airport_Name   VARCHAR(120) NOT NULL,
  City           VARCHAR(80) NOT NULL,
  Country        VARCHAR(80) NOT NULL
);

CREATE TABLE Route (
  Route_ID               INT AUTO_INCREMENT PRIMARY KEY,
  Origin_Airport_ID      INT NOT NULL,
  Destination_Airport_ID INT NOT NULL,
  Distance_KM            DECIMAL(8,2) CHECK (Distance_KM > 0),
  Route_Status           VARCHAR(15) NOT NULL DEFAULT 'Active',
  CONSTRAINT chk_route_diff CHECK (Origin_Airport_ID <> Destination_Airport_ID),
  CONSTRAINT fk_route_origin FOREIGN KEY (Origin_Airport_ID) REFERENCES Airport(Airport_ID),
  CONSTRAINT fk_route_dest   FOREIGN KEY (Destination_Airport_ID) REFERENCES Airport(Airport_ID)
);

CREATE TABLE Aircraft (
  Aircraft_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Airline_ID      INT NOT NULL,
  Registration_No VARCHAR(30) NOT NULL UNIQUE,
  Model           VARCHAR(80),
  Capacity        INT NOT NULL CHECK (Capacity > 0),
  CONSTRAINT fk_aircraft_airline FOREIGN KEY (Airline_ID) REFERENCES Airline(Airline_ID)
);

CREATE TABLE Flight (
  Flight_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Flight_Number  VARCHAR(15) NOT NULL,
  Airline_ID     INT NOT NULL,
  Route_ID       INT NOT NULL,
  Aircraft_ID    INT NOT NULL,
  Departure_Time DATETIME NOT NULL,
  Arrival_Time   DATETIME NOT NULL,
  Flight_Status  VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
  CONSTRAINT chk_flight_time CHECK (Arrival_Time > Departure_Time),
  CONSTRAINT fk_flight_airline  FOREIGN KEY (Airline_ID)  REFERENCES Airline(Airline_ID),
  CONSTRAINT fk_flight_route    FOREIGN KEY (Route_ID)    REFERENCES Route(Route_ID),
  CONSTRAINT fk_flight_aircraft FOREIGN KEY (Aircraft_ID) REFERENCES Aircraft(Aircraft_ID)
);

CREATE TABLE Passenger (
  Passenger_ID  INT AUTO_INCREMENT PRIMARY KEY,
  First_Name    VARCHAR(60) NOT NULL,
  Last_Name     VARCHAR(60) NOT NULL,
  Email         VARCHAR(150) NOT NULL UNIQUE,
  Phone         VARCHAR(25),
  Date_of_Birth DATE,
  Passport_No   VARCHAR(30) UNIQUE
);

CREATE TABLE Booking (
  Booking_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Passenger_ID   INT NOT NULL,
  Flight_ID      INT NOT NULL,
  Booking_Date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Booking_Status VARCHAR(20) NOT NULL DEFAULT 'Pending'
                 CHECK (Booking_Status IN ('Pending','Confirmed','Cancelled','Completed')),
  Total_Amount   DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Total_Amount >= 0),
  CONSTRAINT fk_booking_passenger FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID),
  CONSTRAINT fk_booking_flight    FOREIGN KEY (Flight_ID)    REFERENCES Flight(Flight_ID)
);

CREATE TABLE Booking_Passenger (
  Booking_ID     INT NOT NULL,
  Passenger_ID   INT NOT NULL,
  Passenger_Type VARCHAR(20) NOT NULL DEFAULT 'Adult'
                 CHECK (Passenger_Type IN ('Adult','Child','Infant')),
  PRIMARY KEY (Booking_ID, Passenger_ID),
  CONSTRAINT fk_bp_booking   FOREIGN KEY (Booking_ID)   REFERENCES Booking(Booking_ID) ON DELETE CASCADE,
  CONSTRAINT fk_bp_passenger FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID)
);

CREATE TABLE Ticket (
  Ticket_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Booking_ID    INT NOT NULL,
  Ticket_Number VARCHAR(30) NOT NULL UNIQUE,
  Issue_Date    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Ticket_Status VARCHAR(20) NOT NULL DEFAULT 'Issued'
                CHECK (Ticket_Status IN ('Issued','Used','Cancelled','Refunded')),
  Fare          DECIMAL(10,2) NOT NULL CHECK (Fare >= 0),
  CONSTRAINT fk_ticket_booking FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
);

CREATE TABLE Payment (
  Payment_ID            INT AUTO_INCREMENT PRIMARY KEY,
  Booking_ID            INT NOT NULL,
  Payment_Date          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Amount                DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
  Payment_Method        VARCHAR(25) NOT NULL,
  Payment_Status        VARCHAR(20) NOT NULL DEFAULT 'Pending'
                        CHECK (Payment_Status IN ('Pending','Successful','Failed','Refunded')),
  Transaction_Reference VARCHAR(120) UNIQUE,
  CONSTRAINT fk_payment_booking FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
);

CREATE TABLE Seat (
  Seat_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Aircraft_ID INT NOT NULL,
  Seat_Number VARCHAR(8) NOT NULL,
  Seat_Class  VARCHAR(20) NOT NULL
              CHECK (Seat_Class IN ('Economy','Premium Economy','Business','First')),
  Seat_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
  CONSTRAINT uq_seat UNIQUE (Aircraft_ID, Seat_Number),
  CONSTRAINT fk_seat_aircraft FOREIGN KEY (Aircraft_ID) REFERENCES Aircraft(Aircraft_ID)
);

CREATE TABLE Passenger_Seat_Assignment (
  Assignment_ID   INT AUTO_INCREMENT PRIMARY KEY,
  Passenger_ID    INT NOT NULL,
  Flight_ID       INT NOT NULL,
  Seat_ID         INT NOT NULL,
  Assignment_Date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  Seat_Status     VARCHAR(20) NOT NULL DEFAULT 'Assigned',
  CONSTRAINT fk_psa_passenger FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID),
  CONSTRAINT fk_psa_flight    FOREIGN KEY (Flight_ID)    REFERENCES Flight(Flight_ID),
  CONSTRAINT fk_psa_seat      FOREIGN KEY (Seat_ID)      REFERENCES Seat(Seat_ID)
);

CREATE TABLE Baggage (
  Baggage_ID     INT AUTO_INCREMENT PRIMARY KEY,
  Passenger_ID   INT NOT NULL,
  Flight_ID      INT NOT NULL,
  Weight_KG      DECIMAL(5,2) NOT NULL CHECK (Weight_KG > 0),
  Baggage_Tag    VARCHAR(30) NOT NULL UNIQUE,
  Baggage_Status VARCHAR(20) NOT NULL DEFAULT 'Checked-in',
  CONSTRAINT fk_baggage_passenger FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID),
  CONSTRAINT fk_baggage_flight    FOREIGN KEY (Flight_ID)    REFERENCES Flight(Flight_ID)
);

CREATE TABLE Crew_Member (
  Crew_ID           INT AUTO_INCREMENT PRIMARY KEY,
  First_Name        VARCHAR(60) NOT NULL,
  Last_Name         VARCHAR(60) NOT NULL,
  Crew_Role         VARCHAR(30) NOT NULL,
  Phone             VARCHAR(25),
  Employment_Status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

CREATE TABLE Crew_Assignment (
  Crew_Assignment_ID INT AUTO_INCREMENT PRIMARY KEY,
  Crew_ID            INT NOT NULL,
  Flight_ID          INT NOT NULL,
  Duty_Role          VARCHAR(30) NOT NULL,
  Assignment_Date    DATE NOT NULL,
  CONSTRAINT uq_crew_flight_date UNIQUE (Crew_ID, Flight_ID, Assignment_Date),
  CONSTRAINT fk_ca_crew   FOREIGN KEY (Crew_ID)   REFERENCES Crew_Member(Crew_ID),
  CONSTRAINT fk_ca_flight FOREIGN KEY (Flight_ID) REFERENCES Flight(Flight_ID)
);

-- ============================================================
-- PHASE 3 - SAMPLE DATA
-- ============================================================

INSERT INTO Airline (Airline_ID, Airline_Name, IATA_Code, Country, Contact_Email) VALUES
(1, 'Skyline Air India', 'SK', 'India', 'support@skylineair.example'),
(2, 'Himalaya Airways',  'HA', 'India', 'care@himalayaair.example');

INSERT INTO Airport (Airport_ID, Airport_Code, Airport_Name, City, Country) VALUES
(1, 'DEL', 'Indira Gandhi International Airport', 'New Delhi', 'India'),
(2, 'BOM', 'Chhatrapati Shivaji Maharaj International Airport', 'Mumbai', 'India'),
(3, 'BLR', 'Kempegowda International Airport', 'Bengaluru', 'India'),
(4, 'IXC', 'Chandigarh International Airport', 'Chandigarh', 'India');

INSERT INTO Route (Route_ID, Origin_Airport_ID, Destination_Airport_ID, Distance_KM, Route_Status) VALUES
(1, 1, 2, 1148.00, 'Active'),
(2, 2, 3,  842.00, 'Active'),
(3, 4, 1,  235.00, 'Active');

INSERT INTO Aircraft (Aircraft_ID, Airline_ID, Registration_No, Model, Capacity) VALUES
(1, 1, 'VT-SKA', 'Airbus A320',     180),
(2, 1, 'VT-SKB', 'Boeing 737-800',  189),
(3, 2, 'VT-HAA', 'ATR 72-600',       72);

INSERT INTO Flight (Flight_ID, Flight_Number, Airline_ID, Route_ID, Aircraft_ID, Departure_Time, Arrival_Time, Flight_Status) VALUES
(1, 'SK101', 1, 1, 1, '2026-12-10 08:00:00', '2026-12-10 10:10:00', 'Scheduled'),
(2, 'SK202', 1, 2, 2, '2026-12-11 14:30:00', '2026-12-11 16:25:00', 'Scheduled'),
(3, 'HA303', 2, 3, 3, '2026-12-12 09:15:00', '2026-12-12 10:05:00', 'Scheduled');

INSERT INTO Passenger (Passenger_ID, First_Name, Last_Name, Email, Phone, Date_of_Birth, Passport_No) VALUES
(1, 'Aarav',  'Mehta', 'aarav.mehta@example.test',  '9876501001', '1999-04-12', 'P1234567'),
(2, 'Simran', 'Kaur',  'simran.kaur@example.test',  '9876501002', '2000-09-20', 'P2345678'),
(3, 'Rohit',  'Verma', 'rohit.verma@example.test',  '9876501003', '1995-01-30', 'P3456789'),
(4, 'Diya',   'Nair',  'diya.nair@example.test',    '9876501004', '2012-06-15', NULL);

INSERT INTO Booking (Booking_ID, Passenger_ID, Flight_ID, Booking_Date, Booking_Status, Total_Amount) VALUES
(1, 1, 1, '2026-11-01 10:00:00', 'Confirmed', 12400.00),
(2, 3, 2, '2026-11-02 12:30:00', 'Confirmed',  7600.00),
(3, 3, 3, '2026-11-05 09:45:00', 'Pending',    3100.00);

INSERT INTO Booking_Passenger (Booking_ID, Passenger_ID, Passenger_Type) VALUES
(1, 1, 'Adult'), (1, 2, 'Adult'), (2, 3, 'Adult'), (3, 3, 'Adult'), (3, 4, 'Child');

INSERT INTO Ticket (Ticket_ID, Booking_ID, Ticket_Number, Issue_Date, Ticket_Status, Fare) VALUES
(1, 1, 'TKT-0001', '2026-11-01 10:10:00', 'Issued', 6200.00),
(2, 1, 'TKT-0002', '2026-11-01 10:10:00', 'Issued', 6200.00),
(3, 2, 'TKT-0003', '2026-11-02 12:40:00', 'Issued', 4800.00);

INSERT INTO Payment (Payment_ID, Booking_ID, Payment_Date, Amount, Payment_Method, Payment_Status, Transaction_Reference) VALUES
(1, 1, '2026-11-01 10:05:00', 12400.00, 'UPI',         'Successful', 'TXN-A1001'),
(2, 2, '2026-11-02 12:35:00',  4800.00, 'Card',        'Failed',     'TXN-B2001'),
(3, 2, '2026-11-02 12:38:00',  4800.00, 'Card',        'Successful', 'TXN-B2002'),
(4, 3, '2026-11-05 09:50:00',  3100.00, 'Net Banking', 'Pending',    'TXN-C3001');

INSERT INTO Seat (Seat_ID, Aircraft_ID, Seat_Number, Seat_Class, Seat_Status) VALUES
(1, 1, '1A',  'Business', 'Available'),
(2, 1, '12A', 'Economy',  'Available'),
(3, 1, '12B', 'Economy',  'Available'),
(4, 2, '14C', 'Economy',  'Available');

INSERT INTO Passenger_Seat_Assignment (Assignment_ID, Passenger_ID, Flight_ID, Seat_ID, Assignment_Date, Seat_Status) VALUES
(1, 1, 1, 2, '2026-11-01 10:15:00', 'Assigned'),
(2, 2, 1, 3, '2026-11-01 10:15:00', 'Assigned'),
(3, 3, 2, 4, '2026-11-02 12:45:00', 'Assigned');

INSERT INTO Baggage (Baggage_ID, Passenger_ID, Flight_ID, Weight_KG, Baggage_Tag, Baggage_Status) VALUES
(1, 1, 1, 18.50, 'BAG-1001', 'Checked-in'),
(2, 2, 1, 22.00, 'BAG-1002', 'Loaded'),
(3, 3, 2, 15.25, 'BAG-2001', 'Checked-in');

INSERT INTO Crew_Member (Crew_ID, First_Name, Last_Name, Crew_Role, Phone, Employment_Status) VALUES
(1, 'Neha',  'Kapoor', 'Pilot',      '9876502001', 'Active'),
(2, 'Arjun', 'Rao',    'Co-Pilot',   '9876502002', 'Active'),
(3, 'Pooja', 'Nair',   'Cabin Crew', '9876502003', 'Active');

INSERT INTO Crew_Assignment (Crew_Assignment_ID, Crew_ID, Flight_ID, Duty_Role, Assignment_Date) VALUES
(1, 1, 1, 'Captain',       '2026-12-10'),
(2, 2, 1, 'First Officer', '2026-12-10'),
(3, 3, 1, 'Purser',        '2026-12-10'),
(4, 1, 2, 'Captain',       '2026-12-11');

-- ============================================================
-- PHASE 3 - VERIFICATION AND JOIN QUERIES
-- ============================================================

SHOW TABLES;

-- Bookings with passenger, flight and airports
SELECT b.Booking_ID, CONCAT(p.First_Name,' ',p.Last_Name) AS Booked_By, f.Flight_Number,
       o.Airport_Code AS From_Apt, d.Airport_Code AS To_Apt, f.Departure_Time, b.Booking_Status
FROM Booking b
JOIN Passenger p ON b.Passenger_ID = p.Passenger_ID
JOIN Flight f    ON b.Flight_ID = f.Flight_ID
JOIN Route r     ON f.Route_ID = r.Route_ID
JOIN Airport o   ON r.Origin_Airport_ID = o.Airport_ID
JOIN Airport d   ON r.Destination_Airport_ID = d.Airport_ID
ORDER BY b.Booking_ID;

-- Travellers and tickets per booking
SELECT b.Booking_ID, COUNT(DISTINCT bp.Passenger_ID) AS Travellers, COUNT(DISTINCT t.Ticket_ID) AS Tickets
FROM Booking b
JOIN Booking_Passenger bp ON b.Booking_ID = bp.Booking_ID
LEFT JOIN Ticket t        ON t.Booking_ID = b.Booking_ID
GROUP BY b.Booking_ID ORDER BY b.Booking_ID;

-- Seat assignments with aircraft
SELECT f.Flight_Number, CONCAT(p.First_Name,' ',p.Last_Name) AS Passenger,
       s.Seat_Number, s.Seat_Class, a.Registration_No
FROM Passenger_Seat_Assignment psa
JOIN Passenger p ON psa.Passenger_ID = p.Passenger_ID
JOIN Flight f    ON psa.Flight_ID = f.Flight_ID
JOIN Seat s      ON psa.Seat_ID = s.Seat_ID
JOIN Aircraft a  ON f.Aircraft_ID = a.Aircraft_ID
ORDER BY f.Flight_ID, s.Seat_Number;

-- Crew roster per flight
SELECT f.Flight_Number, CONCAT(c.First_Name,' ',c.Last_Name) AS Crew, ca.Duty_Role, ca.Assignment_Date
FROM Crew_Assignment ca
JOIN Crew_Member c ON ca.Crew_ID = c.Crew_ID
JOIN Flight f      ON ca.Flight_ID = f.Flight_ID
ORDER BY f.Flight_ID, ca.Crew_Assignment_ID;

-- Payment attempts per booking
SELECT b.Booking_ID, b.Total_Amount, COUNT(p.Payment_ID) AS Attempts,
       COALESCE(SUM(CASE WHEN p.Payment_Status='Successful' THEN p.Amount END),0) AS Paid
FROM Booking b LEFT JOIN Payment p ON b.Booking_ID = p.Booking_ID
GROUP BY b.Booking_ID, b.Total_Amount ORDER BY b.Booking_ID;

-- Baggage with passenger, flight and airline
SELECT CONCAT(p.First_Name,' ',p.Last_Name) AS Passenger, bg.Baggage_Tag, bg.Weight_KG,
       f.Flight_Number, al.Airline_Name
FROM Baggage bg
JOIN Passenger p ON bg.Passenger_ID = p.Passenger_ID
JOIN Flight f    ON bg.Flight_ID = f.Flight_ID
JOIN Airline al  ON f.Airline_ID = al.Airline_ID
ORDER BY bg.Baggage_ID;

-- Constraint tests (each one is REJECTED by the database; commented out because
-- Workbench stops a script at the first error. Run them one at a time if needed.)
-- INSERT INTO Flight (Flight_Number, Airline_ID, Route_ID, Aircraft_ID, Departure_Time, Arrival_Time) VALUES ('X1',1,99,1,'2026-12-20 08:00:00','2026-12-20 09:00:00');  -- unknown FK
-- INSERT INTO Airline (Airline_Name, IATA_Code) VALUES ('Dup Air','SK');                                                                                   -- duplicate IATA_Code
-- INSERT INTO Flight (Flight_Number, Airline_ID, Route_ID, Aircraft_ID, Departure_Time, Arrival_Time) VALUES ('X2',1,1,1,'2026-12-20 10:00:00','2026-12-20 09:00:00');  -- arrival before departure
-- INSERT INTO Route (Origin_Airport_ID, Destination_Airport_ID, Distance_KM) VALUES (1,1,100);                                                             -- origin = destination
-- INSERT INTO Aircraft (Airline_ID, Registration_No, Model, Capacity) VALUES (1,'VT-ZZZ','Test',0);                                                         -- capacity 0
-- INSERT INTO Seat (Aircraft_ID, Seat_Number, Seat_Class) VALUES (1,'12A','Economy');                                                                      -- duplicate seat
-- INSERT INTO Payment (Booking_ID, Amount, Payment_Method) VALUES (1,-5,'UPI');                                                                            -- negative amount
-- DELETE FROM Airline WHERE Airline_ID = 1;                                                                                                                -- referenced by other rows

-- ============================================================
-- PHASE 4 - SUPPORT TABLES
-- ============================================================

-- Support table 1: output of the flight-load cursor program
DROP TABLE IF EXISTS Flight_Load_Report;
CREATE TABLE Flight_Load_Report (
  Report_ID       INT AUTO_INCREMENT PRIMARY KEY,
  Flight_ID       INT NOT NULL,
  Flight_Number   VARCHAR(15) NOT NULL,
  Capacity        INT NOT NULL,
  Booked_Seats    INT NOT NULL,
  Available_Seats INT NOT NULL,
  Load_Percent    DECIMAL(5,2) NOT NULL,
  Load_Status     VARCHAR(20) NOT NULL,
  Generated_On    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_flr_flight FOREIGN KEY (Flight_ID) REFERENCES Flight(Flight_ID) ON DELETE CASCADE
);

-- Support table 2: audit trail written by the booking trigger
DROP TABLE IF EXISTS Booking_Audit_Log;
CREATE TABLE Booking_Audit_Log (
  Log_ID      INT AUTO_INCREMENT PRIMARY KEY,
  Booking_ID  INT NOT NULL,
  Old_Status  VARCHAR(20) NOT NULL,
  New_Status  VARCHAR(20) NOT NULL,
  Changed_By  VARCHAR(100) NOT NULL,
  Changed_On  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- PHASE 4 - FUNCTIONS (2)
-- ============================================================

DROP FUNCTION IF EXISTS fn_available_seats;
DROP FUNCTION IF EXISTS fn_baggage_excess_fee;
DELIMITER $$

CREATE FUNCTION fn_available_seats(p_flight_id INT)
RETURNS INT
READS SQL DATA
BEGIN
  DECLARE v_capacity INT;
  DECLARE v_booked   INT DEFAULT 0;

  -- If the flight does not exist, the SELECT returns no row: keep v_capacity NULL
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_capacity = NULL;

  SELECT a.Capacity INTO v_capacity
  FROM Flight f
  JOIN Aircraft a ON a.Aircraft_ID = f.Aircraft_ID
  WHERE f.Flight_ID = p_flight_id;

  IF v_capacity IS NULL THEN
    RETURN -1;                         -- -1 = invalid flight
  END IF;

  SELECT COUNT(*) INTO v_booked
  FROM Booking_Passenger bp
  JOIN Booking b ON b.Booking_ID = bp.Booking_ID
  WHERE b.Flight_ID = p_flight_id
    AND b.Booking_Status IN ('Pending', 'Confirmed');

  RETURN GREATEST(v_capacity - v_booked, 0);
END$$

CREATE FUNCTION fn_baggage_excess_fee(p_baggage_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_weight    DECIMAL(5,2);
  DECLARE v_passenger INT;
  DECLARE v_flight    INT;
  DECLARE v_class     VARCHAR(20) DEFAULT 'Economy';   -- used if no seat is assigned
  DECLARE v_allowance INT;
  DECLARE v_excess    DECIMAL(5,2);
  DECLARE c_rate_per_kg DECIMAL(8,2) DEFAULT 500.00;   -- Rs. per extra kg

  -- No matching row must not stop the function; the checks below handle it
  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT Weight_KG, Passenger_ID, Flight_ID
    INTO v_weight, v_passenger, v_flight
  FROM Baggage
  WHERE Baggage_ID = p_baggage_id;

  IF v_weight IS NULL THEN
    RETURN -1;                         -- -1 = baggage record not found
  END IF;

  -- Seat class decides the free allowance; if no seat row exists, 'Economy' stays
  SELECT s.Seat_Class INTO v_class
  FROM Passenger_Seat_Assignment psa
  JOIN Seat s ON s.Seat_ID = psa.Seat_ID
  WHERE psa.Passenger_ID = v_passenger AND psa.Flight_ID = v_flight
  LIMIT 1;

  SET v_allowance = CASE v_class
                      WHEN 'Economy'         THEN 20
                      WHEN 'Premium Economy' THEN 25
                      WHEN 'Business'        THEN 30
                      WHEN 'First'           THEN 40
                      ELSE 20
                    END;

  SET v_excess = v_weight - v_allowance;
  IF v_excess <= 0 THEN
    RETURN 0.00;
  END IF;
  RETURN ROUND(v_excess * c_rate_per_kg, 2);
END$$

DELIMITER ;

-- ============================================================
-- PHASE 4 - STORED PROCEDURES (2)
-- ============================================================

DROP PROCEDURE IF EXISTS sp_create_booking;
DROP PROCEDURE IF EXISTS sp_cancel_booking;
DELIMITER $$

CREATE PROCEDURE sp_create_booking(
  IN  p_passenger_id   INT,
  IN  p_flight_id      INT,
  IN  p_total_amount   DECIMAL(10,2),
  IN  p_passenger_type VARCHAR(20),
  OUT p_booking_id     INT,
  OUT p_message        VARCHAR(255))
BEGIN
  DECLARE v_count  INT DEFAULT 0;
  DECLARE v_status VARCHAR(20);
  DECLARE v_err    TEXT;

  -- Any error (our SIGNALs or a constraint violation) lands here
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
    ROLLBACK;
    SET p_booking_id = NULL;
    SET p_message = CONCAT('FAILED: ', v_err);
  END;

  SET p_booking_id = NULL;

  -- 1. Validate inputs
  IF p_total_amount IS NULL OR p_total_amount < 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Total amount must be zero or more';
  END IF;

  SELECT COUNT(*) INTO v_count FROM Passenger WHERE Passenger_ID = p_passenger_id;
  IF v_count = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Passenger does not exist';
  END IF;

  SELECT Flight_Status INTO v_status FROM Flight WHERE Flight_ID = p_flight_id;
  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Flight does not exist';
  ELSEIF v_status <> 'Scheduled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Flight is not open for booking';
  END IF;

  IF fn_available_seats(p_flight_id) <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No seats available on this flight';
  END IF;

  -- 2. Create the booking and its traveller as one unit of work
  START TRANSACTION;
    INSERT INTO Booking (Passenger_ID, Flight_ID, Total_Amount)
    VALUES (p_passenger_id, p_flight_id, p_total_amount);

    SET p_booking_id = LAST_INSERT_ID();

    INSERT INTO Booking_Passenger (Booking_ID, Passenger_ID, Passenger_Type)
    VALUES (p_booking_id, p_passenger_id, p_passenger_type);
  COMMIT;

  SET p_message = CONCAT('SUCCESS: Booking ', p_booking_id, ' created (Pending)');
END$$

CREATE PROCEDURE sp_cancel_booking(
  IN  p_booking_id    INT,
  OUT p_refund_amount DECIMAL(10,2),
  OUT p_message       VARCHAR(255))
BEGIN
  DECLARE v_status        VARCHAR(20);
  DECLARE v_flight_id     INT;
  DECLARE v_flight_status VARCHAR(20);
  DECLARE v_tickets       INT DEFAULT 0;
  DECLARE v_seats         INT DEFAULT 0;
  DECLARE v_err           TEXT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
    ROLLBACK;
    SET p_refund_amount = 0;
    SET p_message = CONCAT('FAILED: ', v_err);
  END;

  SET p_refund_amount = 0;

  -- 1. Validate the booking
  SELECT b.Booking_Status, b.Flight_ID, f.Flight_Status
    INTO v_status, v_flight_id, v_flight_status
  FROM Booking b
  JOIN Flight f ON f.Flight_ID = b.Flight_ID
  WHERE b.Booking_ID = p_booking_id;

  IF v_status IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking does not exist';
  ELSEIF v_status = 'Cancelled' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking is already cancelled';
  ELSEIF v_status = 'Completed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A completed booking cannot be cancelled';
  ELSEIF v_flight_status NOT IN ('Scheduled', 'Delayed') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Flight is no longer open for cancellation';
  END IF;

  -- 2. Cancel everything linked to the booking atomically
  START TRANSACTION;

    SELECT COALESCE(SUM(Amount), 0) INTO p_refund_amount
    FROM Payment
    WHERE Booking_ID = p_booking_id AND Payment_Status = 'Successful';

    UPDATE Payment SET Payment_Status = 'Refunded'
    WHERE Booking_ID = p_booking_id AND Payment_Status = 'Successful';

    UPDATE Ticket
       SET Ticket_Status = IF(p_refund_amount > 0, 'Refunded', 'Cancelled')
    WHERE Booking_ID = p_booking_id AND Ticket_Status = 'Issued';
    SET v_tickets = ROW_COUNT();

    DELETE psa
    FROM Passenger_Seat_Assignment psa
    JOIN Booking_Passenger bp ON bp.Passenger_ID = psa.Passenger_ID
    WHERE bp.Booking_ID = p_booking_id AND psa.Flight_ID = v_flight_id;
    SET v_seats = ROW_COUNT();

    UPDATE Booking SET Booking_Status = 'Cancelled' WHERE Booking_ID = p_booking_id;

  COMMIT;

  SET p_message = CONCAT('SUCCESS: Booking ', p_booking_id, ' cancelled. Tickets closed: ',
                         v_tickets, ', seats released: ', v_seats);
END$$

DELIMITER ;

-- ============================================================
-- PHASE 4 - CURSOR PROGRAMS (2)
-- ============================================================

DROP PROCEDURE IF EXISTS sp_flight_load_report;
DROP PROCEDURE IF EXISTS sp_reconcile_pending_bookings;
DELIMITER $$

CREATE PROCEDURE sp_flight_load_report()
BEGIN
  DECLARE v_done      INT DEFAULT 0;
  DECLARE v_flight_id INT;
  DECLARE v_flight_no VARCHAR(15);
  DECLARE v_capacity  INT;
  DECLARE v_available INT;
  DECLARE v_booked    INT;
  DECLARE v_pct       DECIMAL(5,2);
  DECLARE v_label     VARCHAR(20);
  DECLARE v_err       TEXT;

  DECLARE cur_flights CURSOR FOR
    SELECT f.Flight_ID, f.Flight_Number, a.Capacity
    FROM Flight f
    JOIN Aircraft a ON a.Aircraft_ID = f.Aircraft_ID
    WHERE f.Flight_Status IN ('Scheduled', 'Delayed')
    ORDER BY f.Flight_ID;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
    ROLLBACK;
    SELECT CONCAT('Report failed: ', v_err) AS Error_Message;
  END;

  START TRANSACTION;
  DELETE FROM Flight_Load_Report;

  OPEN cur_flights;
  read_loop: LOOP
    FETCH cur_flights INTO v_flight_id, v_flight_no, v_capacity;
    IF v_done = 1 THEN
      LEAVE read_loop;
    END IF;

    SET v_available = fn_available_seats(v_flight_id);
    SET v_booked    = v_capacity - v_available;
    SET v_pct       = ROUND(v_booked * 100 / v_capacity, 2);
    SET v_label     = CASE
                        WHEN v_pct >= 90 THEN 'Almost Full'
                        WHEN v_pct >= 60 THEN 'Healthy'
                        WHEN v_pct >= 30 THEN 'Moderate'
                        ELSE 'Low'
                      END;

    INSERT INTO Flight_Load_Report
      (Flight_ID, Flight_Number, Capacity, Booked_Seats, Available_Seats, Load_Percent, Load_Status)
    VALUES
      (v_flight_id, v_flight_no, v_capacity, v_booked, v_available, v_pct, v_label);
  END LOOP;
  CLOSE cur_flights;

  COMMIT;

  SELECT Flight_Number, Capacity, Booked_Seats, Available_Seats, Load_Percent, Load_Status
  FROM Flight_Load_Report
  ORDER BY Load_Percent DESC, Flight_Number;
END$$

CREATE PROCEDURE sp_reconcile_pending_bookings(
  OUT p_confirmed     INT,
  OUT p_still_pending INT)
BEGIN
  DECLARE v_done       INT DEFAULT 0;
  DECLARE v_booking_id INT;
  DECLARE v_total      DECIMAL(10,2);
  DECLARE v_paid       DECIMAL(10,2);
  DECLARE v_err        TEXT;

  DECLARE cur_pending CURSOR FOR
    SELECT b.Booking_ID, b.Total_Amount,
           COALESCE(SUM(CASE WHEN p.Payment_Status = 'Successful' THEN p.Amount END), 0)
    FROM Booking b
    LEFT JOIN Payment p ON p.Booking_ID = b.Booking_ID
    WHERE b.Booking_Status = 'Pending'
    GROUP BY b.Booking_ID, b.Total_Amount
    ORDER BY b.Booking_ID;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 v_err = MESSAGE_TEXT;
    ROLLBACK;
    SET p_confirmed = -1;
    SET p_still_pending = -1;
    SELECT CONCAT('Reconciliation failed: ', v_err) AS Error_Message;
  END;

  SET p_confirmed = 0;
  SET p_still_pending = 0;

  START TRANSACTION;
  OPEN cur_pending;
  read_loop: LOOP
    FETCH cur_pending INTO v_booking_id, v_total, v_paid;
    IF v_done = 1 THEN
      LEAVE read_loop;
    END IF;

    IF v_total > 0 AND v_paid >= v_total THEN
      UPDATE Booking SET Booking_Status = 'Confirmed' WHERE Booking_ID = v_booking_id;
      SET p_confirmed = p_confirmed + 1;
    ELSE
      SET p_still_pending = p_still_pending + 1;
    END IF;
  END LOOP;
  CLOSE cur_pending;
  COMMIT;
END$$

DELIMITER ;

-- ============================================================
-- PHASE 4 - TRIGGERS (2)
-- ============================================================

DROP TRIGGER IF EXISTS trg_psa_before_insert;
DROP TRIGGER IF EXISTS trg_booking_before_update;
DELIMITER $$

CREATE TRIGGER trg_psa_before_insert
BEFORE INSERT ON Passenger_Seat_Assignment
FOR EACH ROW
BEGIN
  DECLARE v_flight_aircraft INT;
  DECLARE v_seat_aircraft   INT;
  DECLARE v_count           INT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

  SELECT Aircraft_ID INTO v_flight_aircraft FROM Flight WHERE Flight_ID = NEW.Flight_ID;
  SELECT Aircraft_ID INTO v_seat_aircraft   FROM Seat   WHERE Seat_ID   = NEW.Seat_ID;

  IF v_flight_aircraft IS NULL OR v_seat_aircraft IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid flight or seat';
  END IF;

  -- Rule 1: the seat must belong to the aircraft flying this flight
  IF v_flight_aircraft <> v_seat_aircraft THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Seat does not belong to the aircraft assigned to this flight';
  END IF;

  -- Rule 2: one seat cannot be given to two passengers on the same flight
  SELECT COUNT(*) INTO v_count
  FROM Passenger_Seat_Assignment
  WHERE Flight_ID = NEW.Flight_ID AND Seat_ID = NEW.Seat_ID;
  IF v_count > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat is already assigned on this flight';
  END IF;

  -- Rule 3: one passenger cannot hold two seats on the same flight
  SELECT COUNT(*) INTO v_count
  FROM Passenger_Seat_Assignment
  WHERE Flight_ID = NEW.Flight_ID AND Passenger_ID = NEW.Passenger_ID;
  IF v_count > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Passenger already has a seat on this flight';
  END IF;
END$$

CREATE TRIGGER trg_booking_before_update
BEFORE UPDATE ON Booking
FOR EACH ROW
BEGIN
  DECLARE v_paid DECIMAL(10,2) DEFAULT 0;

  -- Rule 1: closed bookings are frozen (status and amount)
  IF OLD.Booking_Status IN ('Cancelled', 'Completed')
     AND (NEW.Booking_Status <> OLD.Booking_Status OR NEW.Total_Amount <> OLD.Total_Amount) THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Cancelled or completed bookings cannot be modified';
  END IF;

  IF NEW.Booking_Status <> OLD.Booking_Status THEN

    -- Rule 2: a booking can be confirmed only when payments cover the total
    IF NEW.Booking_Status = 'Confirmed' THEN
      SELECT COALESCE(SUM(Amount), 0) INTO v_paid
      FROM Payment
      WHERE Booking_ID = OLD.Booking_ID AND Payment_Status = 'Successful';

      IF v_paid < NEW.Total_Amount THEN
        SIGNAL SQLSTATE '45000'
          SET MESSAGE_TEXT = 'Cannot confirm: successful payments are less than the total amount';
      END IF;
    END IF;

    -- Audit: record every valid status change automatically
    INSERT INTO Booking_Audit_Log (Booking_ID, Old_Status, New_Status, Changed_By)
    VALUES (OLD.Booking_ID, OLD.Booking_Status, NEW.Booking_Status, USER());
  END IF;
END$$

DELIMITER ;

-- ============================================================
-- PHASE 4 - DEMONSTRATION (run in this order; later steps depend on earlier ones)
-- ============================================================

-- Statements that are SUPPOSED to fail are commented out so that Workbench does not
-- stop the script. To show a trigger rejecting bad data, select the line, remove the
-- leading '-- ' and run only that statement.

-- ---------- Function 1: fn_available_seats ----------
-- Available seats for every flight (function used directly inside a SELECT)
SELECT Flight_ID, Flight_Number, fn_available_seats(Flight_ID) AS Available_Seats FROM Flight;

-- Exceptional case: a flight that does not exist
SELECT fn_available_seats(99) AS Invalid_Flight_Result;

-- ---------- Function 2: fn_baggage_excess_fee ----------
-- Excess baggage fee for every checked bag
SELECT bg.Baggage_ID, bg.Baggage_Tag, bg.Weight_KG,
       fn_baggage_excess_fee(bg.Baggage_ID) AS Excess_Fee
FROM Baggage bg;

-- Exceptional case: a baggage record that does not exist
SELECT fn_baggage_excess_fee(999) AS Invalid_Baggage_Result;

-- ---------- Cursor 1: sp_flight_load_report ----------
-- Run the cursor program
CALL sp_flight_load_report();

-- The report is also stored permanently in the report table
SELECT COUNT(*) AS Rows_Stored_In_Report_Table FROM Flight_Load_Report;

-- ---------- Procedure 1: sp_create_booking ----------
-- 1) Valid booking: Simran Kaur (passenger 2) books flight 3 (HA303)
CALL sp_create_booking(2, 3, 3100.00, 'Adult', @bid, @msg);
SELECT @bid AS Booking_ID, @msg AS Message;

-- 2) Invalid passenger (does not exist)
CALL sp_create_booking(99, 1, 5000.00, 'Adult', @bid, @msg);
SELECT @bid AS Booking_ID, @msg AS Message;

-- 3) Invalid passenger type: the CHECK constraint error is also caught by the handler
CALL sp_create_booking(1, 1, 5000.00, 'Senior', @bid, @msg);
SELECT @bid AS Booking_ID, @msg AS Message;

-- Only the valid booking was stored
SELECT Booking_ID, Passenger_ID, Flight_ID, Booking_Status, Total_Amount
FROM Booking ORDER BY Booking_ID;

-- ---------- Cursor 2: sp_reconcile_pending_bookings ----------
-- Before: bookings waiting for confirmation
SELECT Booking_ID, Booking_Status, Total_Amount FROM Booking WHERE Booking_Status = 'Pending';

-- The payment gateway confirms payment 4 (booking 3)
UPDATE Payment SET Payment_Status = 'Successful' WHERE Payment_ID = 4;

-- Run the cursor program
CALL sp_reconcile_pending_bookings(@confirmed, @pending);
SELECT @confirmed AS Bookings_Confirmed, @pending AS Still_Pending;

-- After
SELECT Booking_ID, Booking_Status, Total_Amount FROM Booking ORDER BY Booking_ID;

-- ---------- Procedure 2: sp_cancel_booking ----------
-- Cancel booking 2 (confirmed, one successful and one failed payment)
CALL sp_cancel_booking(2, @refund, @msg);
SELECT @refund AS Refund_Amount, @msg AS Message;

-- Effect on tickets, payments and seat assignments
SELECT Ticket_ID, Booking_ID, Ticket_Status FROM Ticket WHERE Booking_ID = 2;
SELECT Payment_ID, Booking_ID, Amount, Payment_Status FROM Payment WHERE Booking_ID = 2;
SELECT COUNT(*) AS Seat_Assignments_On_Flight_2
FROM Passenger_Seat_Assignment WHERE Flight_ID = 2;

-- Exceptional case 1: cancel the same booking again
CALL sp_cancel_booking(2, @refund, @msg);
SELECT @refund AS Refund_Amount, @msg AS Message;

-- Exceptional case 2: booking that does not exist
CALL sp_cancel_booking(77, @refund, @msg);
SELECT @refund AS Refund_Amount, @msg AS Message;

-- ---------- Trigger 1: trg_psa_before_insert ----------
-- Setup: give aircraft 3 (flight 3) a seat
INSERT INTO Seat (Seat_ID, Aircraft_ID, Seat_Number, Seat_Class)
VALUES (5, 3, '1A', 'Economy');

-- Valid assignment: Diya Nair (passenger 4) gets seat 1A on flight 3
INSERT INTO Passenger_Seat_Assignment (Passenger_ID, Flight_ID, Seat_ID) VALUES (4, 3, 5);
SELECT Assignment_ID, Passenger_ID, Flight_ID, Seat_ID, Seat_Status
FROM Passenger_Seat_Assignment WHERE Flight_ID = 3;

-- Invalid 1: seat 4 belongs to aircraft 2, but flight 1 uses aircraft 1
-- INSERT INTO Passenger_Seat_Assignment (Passenger_ID, Flight_ID, Seat_ID) VALUES (3, 1, 4);   -- run alone: rejected

-- Invalid 2: seat 2 (12A) is already assigned on flight 1
-- INSERT INTO Passenger_Seat_Assignment (Passenger_ID, Flight_ID, Seat_ID) VALUES (3, 1, 2);   -- run alone: rejected

-- Invalid 3: passenger 1 already has seat 12A on flight 1
-- INSERT INTO Passenger_Seat_Assignment (Passenger_ID, Flight_ID, Seat_ID) VALUES (1, 1, 1);   -- run alone: rejected

-- ---------- Trigger 2: trg_booking_before_update ----------
-- Create a new pending booking (Aarav Mehta on flight 2)
CALL sp_create_booking(1, 2, 4800.00, 'Adult', @bid, @msg);
SELECT @bid AS New_Booking_ID, @msg AS Message;

-- Rule 2: confirming without a successful payment is rejected
-- UPDATE Booking SET Booking_Status = 'Confirmed' WHERE Booking_ID = @bid;   -- run alone BEFORE the payment below: rejected

-- Record the payment, then confirming is allowed
INSERT INTO Payment (Booking_ID, Amount, Payment_Method, Payment_Status, Transaction_Reference)
VALUES (@bid, 4800.00, 'UPI', 'Successful', 'TXN-D4001');
UPDATE Booking SET Booking_Status = 'Confirmed' WHERE Booking_ID = @bid;

-- Rule 1: a cancelled booking (booking 2) cannot be re-opened or have its amount changed
-- UPDATE Booking SET Booking_Status = 'Pending' WHERE Booking_ID = 2;   -- run alone: rejected
-- UPDATE Booking SET Total_Amount = 100 WHERE Booking_ID = 2;   -- run alone: rejected

-- Audit trail written automatically by the trigger
SELECT Log_ID, Booking_ID, Old_Status, New_Status, Changed_By
FROM Booking_Audit_Log ORDER BY Log_ID;
