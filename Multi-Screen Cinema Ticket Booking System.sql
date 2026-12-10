-- ============================================================
-- DBMS PROJECT: MULTI-SCREEN CINEMA TICKET BOOKING SYSTEM
-- MySQL 8.0+ | Run in MySQL Workbench, section by section
-- ============================================================

CREATE DATABASE IF NOT EXISTS cinema_booking_db;
USE cinema_booking_db;

-- Clean rebuild (child tables first)
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS cancellation;
DROP TABLE IF EXISTS payment;
DROP TABLE IF EXISTS booking_seat;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS movie_show;
DROP TABLE IF EXISTS seat;
DROP TABLE IF EXISTS screen;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS theatre;
DROP TABLE IF EXISTS movie;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. MOVIE
CREATE TABLE movie (
    movie_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(120) NOT NULL,
    genre VARCHAR(40) NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    language VARCHAR(30) NOT NULL DEFAULT 'Hindi',
    certificate VARCHAR(10) NOT NULL,
    release_date DATE,
    CONSTRAINT chk_movie_duration CHECK (duration_minutes > 0)
);

-- 2. THEATRE
CREATE TABLE theatre (
    theatre_id INT AUTO_INCREMENT PRIMARY KEY,
    theatre_name VARCHAR(120) NOT NULL,
    location VARCHAR(180) NOT NULL,
    UNIQUE (theatre_name, location)
);

-- 3. SCREEN (one theatre has many screens)
CREATE TABLE screen (
    screen_id INT AUTO_INCREMENT PRIMARY KEY,
    theatre_id INT NOT NULL,
    screen_name VARCHAR(40) NOT NULL,
    total_seats INT UNSIGNED NOT NULL DEFAULT 0,
    screen_type VARCHAR(30) NOT NULL DEFAULT 'Standard',
    UNIQUE (theatre_id, screen_name),
    CONSTRAINT chk_screen_seats CHECK (total_seats >= 0),
    CONSTRAINT fk_screen_theatre FOREIGN KEY (theatre_id)
        REFERENCES theatre(theatre_id)
);

-- 4. SEAT (each seat belongs to one screen)
CREATE TABLE seat (
    seat_id INT AUTO_INCREMENT PRIMARY KEY,
    screen_id INT NOT NULL,
    seat_no VARCHAR(8) NOT NULL,
    seat_type VARCHAR(20) NOT NULL DEFAULT 'Regular',
    UNIQUE (screen_id, seat_no),
    CONSTRAINT fk_seat_screen FOREIGN KEY (screen_id)
        REFERENCES screen(screen_id)
);

-- 5. CUSTOMER
CREATE TABLE customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 6. MOVIE_SHOW (show is a reserved SQL word; use movie_show)
CREATE TABLE movie_show (
    show_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id INT NOT NULL,
    screen_id INT NOT NULL,
    show_date DATE NOT NULL,
    show_time TIME NOT NULL,
    ticket_price DECIMAL(8,2) NOT NULL,
    CONSTRAINT chk_ticket_price CHECK (ticket_price > 0),
    CONSTRAINT fk_show_movie FOREIGN KEY (movie_id)
        REFERENCES movie(movie_id),
    CONSTRAINT fk_show_screen FOREIGN KEY (screen_id)
        REFERENCES screen(screen_id),
    UNIQUE (screen_id, show_date, show_time)
);

-- 7. BOOKING
CREATE TABLE booking (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    show_id INT NOT NULL,
    booking_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    booking_status VARCHAR(20) NOT NULL DEFAULT 'Confirmed',
    CONSTRAINT chk_booking_status
        CHECK (booking_status IN ('Confirmed','Cancelled','Pending')),
    CONSTRAINT fk_booking_customer FOREIGN KEY (customer_id)
        REFERENCES customer(customer_id),
    CONSTRAINT fk_booking_show FOREIGN KEY (show_id)
        REFERENCES movie_show(show_id)
);

-- 8. BOOKING_SEAT (associative table; prevents double booking for a show)
CREATE TABLE booking_seat (
    booking_seat_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    show_id INT NOT NULL,
    seat_id INT NOT NULL,
    seat_price DECIMAL(8,2) NOT NULL,
    CONSTRAINT chk_booking_seat_price CHECK (seat_price >= 0),
    CONSTRAINT fk_bs_booking FOREIGN KEY (booking_id)
        REFERENCES booking(booking_id),
    CONSTRAINT fk_bs_show FOREIGN KEY (show_id)
        REFERENCES movie_show(show_id),
    CONSTRAINT fk_bs_seat FOREIGN KEY (seat_id)
        REFERENCES seat(seat_id),
    UNIQUE (show_id, seat_id)
);

-- 9. PAYMENT (one booking may have payment records, e.g. retries)
CREATE TABLE payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(25) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Paid',
    payment_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_payment_amount CHECK (amount >= 0),
    CONSTRAINT chk_payment_method
        CHECK (payment_method IN ('UPI','Card','Net Banking','Cash')),
    CONSTRAINT chk_payment_status
        CHECK (payment_status IN ('Paid','Failed','Refunded','Pending')),
    CONSTRAINT fk_payment_booking FOREIGN KEY (booking_id)
        REFERENCES booking(booking_id)
);

-- 10. CANCELLATION (at most one cancellation per booking)
CREATE TABLE cancellation (
    cancellation_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL UNIQUE,
    reason VARCHAR(250) NOT NULL,
    cancel_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    refund_amount DECIMAL(10,2) NOT NULL DEFAULT 0,
    CONSTRAINT chk_refund_amount CHECK (refund_amount >= 0),
    CONSTRAINT fk_cancellation_booking FOREIGN KEY (booking_id)
        REFERENCES booking(booking_id)
);

-- ALTER demonstration (required by assignment)
ALTER TABLE movie ADD COLUMN description VARCHAR(300) NULL;
ALTER TABLE movie MODIFY COLUMN description VARCHAR(500) NULL;

-- SAMPLE DATA
INSERT INTO movie (title, genre, duration_minutes, language, certificate, release_date, description) VALUES
('Sky Force','Action',125,'Hindi','UA','2025-01-24','Action drama'),
('The Wild Robot','Animation',102,'English','U','2024-09-27','Animated family film'),
('Bhool Bhulaiyaa 3','Comedy Horror',158,'Hindi','UA','2024-11-01','Comedy horror'),
('Interstellar','Sci-Fi',169,'English','UA','2014-11-07','Science fiction film');

INSERT INTO theatre (theatre_name, location) VALUES
('CineMax Central','Rajpura'),
('Galaxy Multiplex','Patiala');

INSERT INTO screen (theatre_id, screen_name, total_seats, screen_type) VALUES
(1,'Screen 1',5,'Standard'),
(1,'Screen 2',5,'IMAX'),
(2,'Screen 1',5,'Standard');

INSERT INTO seat (screen_id, seat_no, seat_type) VALUES
(1,'A1','Regular'),(1,'A2','Regular'),(1,'A3','Premium'),(1,'B1','Regular'),(1,'B2','Premium'),
(2,'A1','Regular'),(2,'A2','Premium'),(2,'A3','Premium'),(2,'B1','Regular'),(2,'B2','Premium'),
(3,'A1','Regular'),(3,'A2','Regular'),(3,'A3','Premium'),(3,'B1','Regular'),(3,'B2','Premium');

INSERT INTO customer (customer_name,email,phone) VALUES
('Aarav Sharma','aarav@example.com','9876500001'),
('Diya Verma','diya@example.com','9876500002'),
('Kabir Singh','kabir@example.com','9876500003'),
('Meera Patel','meera@example.com','9876500004');

INSERT INTO movie_show (movie_id,screen_id,show_date,show_time,ticket_price) VALUES
(1,1,'2026-12-10','10:00:00',220.00),
(1,1,'2026-12-10','14:00:00',250.00),
(2,2,'2026-12-10','11:30:00',300.00),
(3,3,'2026-12-11','18:00:00',200.00),
(4,2,'2026-12-11','20:00:00',350.00);

INSERT INTO booking (customer_id,show_id,booking_status) VALUES
(1,1,'Confirmed'),
(2,1,'Confirmed'),
(3,3,'Confirmed'),
(4,4,'Pending');

-- Each booking gets seats for the corresponding show; unique(show_id,seat_id)
INSERT INTO booking_seat (booking_id,show_id,seat_id,seat_price) VALUES
(1,1,1,220.00),
(1,1,2,220.00),
(2,1,3,220.00),
(3,3,6,300.00),
(4,4,11,200.00);

INSERT INTO payment (booking_id,amount,payment_method,payment_status) VALUES
(1,440.00,'UPI','Paid'),
(2,220.00,'Card','Paid'),
(3,300.00,'UPI','Paid'),
(4,200.00,'Net Banking','Pending');

-- Example cancellation data (booking 4 is pending; cancellation sample marked cancelled)
UPDATE booking SET booking_status='Cancelled' WHERE booking_id=4;
INSERT INTO cancellation (booking_id,reason,refund_amount) VALUES
(4,'Customer changed plans',200.00);
UPDATE payment SET payment_status='Refunded' WHERE booking_id=4;

-- BASIC SELECT / WHERE / ORDER BY / DISTINCT
SELECT * FROM movie;
SELECT title, genre FROM movie WHERE language='Hindi' ORDER BY title;
SELECT DISTINCT genre FROM movie ORDER BY genre;
SELECT * FROM movie_show WHERE ticket_price >= 250 ORDER BY show_date, show_time;

-- UPDATE and DELETE demonstrations (DELETE targets a disposable example row)
UPDATE customer SET customer_name='Aarav S. Sharma' WHERE customer_id=1;
INSERT INTO customer (customer_name,email,phone) VALUES ('Temporary User','temp@example.com','9876500099');
DELETE FROM customer WHERE email='temp@example.com';

-- AGGREGATES, GROUP BY, HAVING
SELECT COUNT(*) AS total_movies FROM movie;
SELECT SUM(amount) AS total_payment_amount FROM payment WHERE payment_status='Paid';
SELECT AVG(ticket_price) AS average_ticket_price FROM movie_show;
SELECT MIN(ticket_price) AS lowest_ticket_price, MAX(ticket_price) AS highest_ticket_price FROM movie_show;
SELECT genre, COUNT(*) AS movie_count FROM movie GROUP BY genre HAVING COUNT(*) >= 1;
SELECT payment_status, COUNT(*) AS payment_count, SUM(amount) AS amount_total
FROM payment GROUP BY payment_status;

-- INNER JOIN
SELECT b.booking_id,c.customer_name,m.title,ms.show_date,ms.show_time,b.booking_status
FROM booking b
INNER JOIN customer c ON c.customer_id=b.customer_id
INNER JOIN movie_show ms ON ms.show_id=b.show_id
INNER JOIN movie m ON m.movie_id=ms.movie_id;

-- LEFT JOIN
SELECT c.customer_name,b.booking_id
FROM customer c LEFT JOIN booking b ON b.customer_id=c.customer_id
ORDER BY c.customer_id;

-- RIGHT JOIN
SELECT b.booking_id,c.customer_name
FROM booking b RIGHT JOIN customer c ON c.customer_id=b.customer_id
ORDER BY c.customer_id;

-- FULL OUTER JOIN equivalent in MySQL (LEFT JOIN + unmatched RIGHT-side rows)
SELECT c.customer_id,c.customer_name,b.booking_id
FROM customer c LEFT JOIN booking b ON b.customer_id=c.customer_id
UNION
SELECT c.customer_id,c.customer_name,b.booking_id
FROM customer c RIGHT JOIN booking b ON b.customer_id=c.customer_id;

-- SUBQUERY / NESTED QUERY
SELECT title FROM movie
WHERE movie_id IN (SELECT movie_id FROM movie_show WHERE ticket_price > 250);

-- UNION
SELECT title AS item FROM movie WHERE language='Hindi'
UNION
SELECT title AS item FROM movie WHERE language='English';

-- INTERSECT equivalent
SELECT DISTINCT m.movie_id,m.title
FROM movie m JOIN movie_show ms ON ms.movie_id=m.movie_id
WHERE m.language='Hindi';

-- MINUS / EXCEPT equivalent (movies with no scheduled show)
SELECT m.movie_id,m.title
FROM movie m
WHERE NOT EXISTS (SELECT 1 FROM movie_show ms WHERE ms.movie_id=m.movie_id);

-- VIEW creation and operations
CREATE OR REPLACE VIEW booking_details_view AS
SELECT b.booking_id,c.customer_name,m.title,ms.show_date,ms.show_time,b.booking_status
FROM booking b
JOIN customer c ON c.customer_id=b.customer_id
JOIN movie_show ms ON ms.show_id=b.show_id
JOIN movie m ON m.movie_id=ms.movie_id;

SELECT * FROM booking_details_view;
-- View removal demonstration:
-- DROP VIEW booking_details_view;

-- DEFAULT demonstration
INSERT INTO customer (customer_name,email,phone) VALUES ('Default Test','default@example.com','9876500098');
SELECT customer_id,customer_name,created_at FROM customer WHERE email='default@example.com';
DELETE FROM customer WHERE email='default@example.com';

-- DATA INTEGRITY TESTS: execute each separately; expected to return an error.
-- Duplicate PK:
-- INSERT INTO movie(movie_id,title,genre,duration_minutes,language,certificate) VALUES (1,'Duplicate','Drama',100,'Hindi','U');
-- Duplicate UNIQUE email:
-- INSERT INTO customer(customer_name,email,phone) VALUES ('Duplicate','aarav@example.com','9876500088');
-- NULL into NOT NULL:
-- INSERT INTO movie(title,genre,duration_minutes,language,certificate) VALUES (NULL,'Drama',100,'Hindi','U');
-- Invalid FK:
-- INSERT INTO booking(customer_id,show_id) VALUES (999,999);
-- Invalid CHECK:
-- INSERT INTO movie(title,genre,duration_minutes,language,certificate) VALUES ('Bad Duration','Drama',0,'Hindi','U');
-- Duplicate seat booking for same show:
-- INSERT INTO booking_seat(booking_id,show_id,seat_id,seat_price) VALUES (2,1,1,220);

-- DROP demonstration: temporary table only, safe to execute
CREATE TABLE drop_demo (demo_id INT PRIMARY KEY, demo_text VARCHAR(30));
DROP TABLE drop_demo;

-- FINAL CHECKS: execute and capture screenshots of result grids
SHOW TABLES;
SELECT * FROM movie;
SELECT * FROM theatre;
SELECT * FROM screen;
SELECT * FROM seat;
SELECT * FROM movie_show;
SELECT * FROM customer;
SELECT * FROM booking;
SELECT * FROM booking_seat;
SELECT * FROM payment;
SELECT * FROM cancellation;
SELECT * FROM booking_details_view;
