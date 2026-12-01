-- CineTicket: MySQL 8 physical schema aligned with src/main/java/ticket2/entity.
-- Every table is seeded with at least five rows (seats has 25 rows).
-- Sample BCrypt value is shared by demo accounts; create/change passwords via the application before real use.
CREATE DATABASE IF NOT EXISTS cineticket CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cineticket;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS tickets;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS booking_seats;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS showtimes;
DROP TABLE IF EXISTS seats;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS cinemas;
DROP TABLE IF EXISTS movie_genres;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  full_name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(255) NULL,
  status VARCHAR(255) NOT NULL,
  role VARCHAR(16) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_users_email UNIQUE (email)
) ENGINE=InnoDB;

CREATE TABLE movies (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  title VARCHAR(255) NOT NULL,
  description VARCHAR(4000) NULL,
  duration INT NULL,
  release_date DATE NULL,
  poster_url VARCHAR(255) NULL,
  director VARCHAR(255) NULL,
  cast_names VARCHAR(255) NULL,
  status VARCHAR(255) NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE genres (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  name VARCHAR(255) NOT NULL,
  description VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_genres_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE movie_genres (
  movie_id BIGINT NOT NULL,
  genre_id BIGINT NOT NULL,
  PRIMARY KEY (movie_id, genre_id),
  CONSTRAINT fk_movie_genres_movie FOREIGN KEY (movie_id) REFERENCES movies(id),
  CONSTRAINT fk_movie_genres_genre FOREIGN KEY (genre_id) REFERENCES genres(id)
) ENGINE=InnoDB;

CREATE TABLE cinemas (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  name VARCHAR(255) NOT NULL,
  address VARCHAR(255) NULL,
  phone VARCHAR(255) NULL,
  status VARCHAR(255) NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE rooms (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  cinema_id BIGINT NOT NULL,
  name VARCHAR(255) NOT NULL,
  room_type VARCHAR(255) NULL,
  status VARCHAR(255) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_rooms_cinema_name UNIQUE (cinema_id, name),
  CONSTRAINT fk_rooms_cinema FOREIGN KEY (cinema_id) REFERENCES cinemas(id)
) ENGINE=InnoDB;

CREATE TABLE seats (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  room_id BIGINT NOT NULL,
  row_label VARCHAR(255) NOT NULL,
  seat_number INT NOT NULL,
  seat_type VARCHAR(255) NULL,
  active BIT(1) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_seats_room_row_number UNIQUE (room_id, row_label, seat_number),
  CONSTRAINT fk_seats_room FOREIGN KEY (room_id) REFERENCES rooms(id)
) ENGINE=InnoDB;

CREATE TABLE showtimes (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  movie_id BIGINT NOT NULL,
  room_id BIGINT NOT NULL,
  start_at DATETIME(6) NOT NULL,
  end_at DATETIME(6) NOT NULL,
  base_price DECIMAL(12,2) NOT NULL,
  status VARCHAR(255) NOT NULL,
  PRIMARY KEY (id),
  KEY ix_showtimes_room_start (room_id, start_at),
  CONSTRAINT fk_showtimes_movie FOREIGN KEY (movie_id) REFERENCES movies(id),
  CONSTRAINT fk_showtimes_room FOREIGN KEY (room_id) REFERENCES rooms(id),
  CONSTRAINT ck_showtimes_interval CHECK (end_at > start_at),
  CONSTRAINT ck_showtimes_price CHECK (base_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE bookings (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  user_id BIGINT NULL,
  sold_by_id BIGINT NULL,
  showtime_id BIGINT NOT NULL,
  customer_name VARCHAR(120) NULL,
  customer_email VARCHAR(254) NULL,
  customer_phone VARCHAR(32) NULL,
  status VARCHAR(255) NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  hold_expires_at DATETIME(6) NOT NULL,
  PRIMARY KEY (id),
  KEY ix_bookings_user (user_id),
  CONSTRAINT fk_bookings_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_bookings_sold_by FOREIGN KEY (sold_by_id) REFERENCES users(id),
  CONSTRAINT fk_bookings_showtime FOREIGN KEY (showtime_id) REFERENCES showtimes(id),
  CONSTRAINT ck_bookings_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE booking_seats (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  booking_id BIGINT NOT NULL,
  showtime_id BIGINT NOT NULL,
  seat_id BIGINT NOT NULL,
  unit_price DECIMAL(12,2) NOT NULL,
  hold_status VARCHAR(255) NOT NULL,
  hold_expires_at DATETIME(6) NOT NULL,
  PRIMARY KEY (id),
  KEY ix_booking_seats_showtime_seat (showtime_id, seat_id),
  CONSTRAINT fk_booking_seats_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
  CONSTRAINT fk_booking_seats_showtime FOREIGN KEY (showtime_id) REFERENCES showtimes(id),
  CONSTRAINT fk_booking_seats_seat FOREIGN KEY (seat_id) REFERENCES seats(id),
  CONSTRAINT ck_booking_seats_price CHECK (unit_price >= 0)
) ENGINE=InnoDB;

CREATE TABLE payments (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  booking_id BIGINT NOT NULL,
  method VARCHAR(255) NULL,
  amount DECIMAL(12,2) NOT NULL,
  status VARCHAR(255) NOT NULL,
  transaction_ref VARCHAR(255) NULL,
  paid_at DATETIME(6) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_payments_transaction_ref UNIQUE (transaction_ref),
  CONSTRAINT fk_payments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id),
  CONSTRAINT ck_payments_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE tickets (
  id BIGINT NOT NULL AUTO_INCREMENT,
  created_at DATETIME(6) NOT NULL,
  updated_at DATETIME(6) NULL,
  booking_seat_id BIGINT NOT NULL,
  ticket_code VARCHAR(255) NOT NULL,
  status VARCHAR(255) NOT NULL,
  issued_at DATETIME(6) NOT NULL,
  used_at DATETIME(6) NULL,
  PRIMARY KEY (id),
  CONSTRAINT uk_tickets_booking_seat UNIQUE (booking_seat_id),
  CONSTRAINT uk_tickets_ticket_code UNIQUE (ticket_code),
  CONSTRAINT fk_tickets_booking_seat FOREIGN KEY (booking_seat_id) REFERENCES booking_seats(id)
) ENGINE=InnoDB;

-- Sample password hash is BCrypt for the demo password `password`.
INSERT INTO users(id,created_at,updated_at,full_name,email,password_hash,phone,status,role) VALUES
(1,'2026-12-01 08:00:00',NULL,'Quản trị CineTicket','admin@example.com','$2a$10$7EqJtq98hPqEX7fNZaFWoO5xzdK4SR2SBdhKXUQbY2p4opT2FImPe','0900000001','ACTIVE','ADMIN'),
(2,'2026-12-01 08:01:00',NULL,'Quản lý Ánh Dương','manager@example.com','$2a$10$7EqJtq98hPqEX7fNZaFWoO5xzdK4SR2SBdhKXUQbY2p4opT2FImPe','0900000002','ACTIVE','MANAGER'),
(3,'2026-12-01 08:02:00',NULL,'Nhân viên quầy','staff@example.com','$2a$10$7EqJtq98hPqEX7fNZaFWoO5xzdK4SR2SBdhKXUQbY2p4opT2FImPe','0900000003','ACTIVE','STAFF'),
(4,'2026-12-01 08:03:00',NULL,'Nguyễn An','an@example.com','$2a$10$7EqJtq98hPqEX7fNZaFWoO5xzdK4SR2SBdhKXUQbY2p4opT2FImPe','0911000001','ACTIVE','CUSTOMER'),
(5,'2026-12-01 08:04:00',NULL,'Trần Bình','binh@example.com','$2a$10$7EqJtq98hPqEX7fNZaFWoO5xzdK4SR2SBdhKXUQbY2p4opT2FImPe','0911000002','ACTIVE','CUSTOMER');

INSERT INTO genres(id,created_at,updated_at,name,description) VALUES
(1,'2026-12-01 08:00:00',NULL,'Khoa học viễn tưởng','Phim khoa học viễn tưởng'),
(2,'2026-12-01 08:00:00',NULL,'Hành động','Phim hành động'),
(3,'2026-12-01 08:00:00',NULL,'Tình cảm','Phim tình cảm'),
(4,'2026-12-01 08:00:00',NULL,'Hoạt hình','Phim hoạt hình'),
(5,'2026-12-01 08:00:00',NULL,'Hài','Phim hài');

INSERT INTO movies(id,created_at,updated_at,title,description,duration,release_date,poster_url,director,cast_names,status) VALUES
(1,'2026-12-01 08:00:00',NULL,'Hành Trình Ánh Sáng','Một chuyến phiêu lưu giàu cảm xúc.',112,'2026-11-20',NULL,'Lê Minh','An, Bình','NOW_SHOWING'),
(2,'2026-12-01 08:00:00',NULL,'Mùa Hè Của Chúng Ta','Câu chuyện tình bạn trong mùa hè.',104,'2026-11-22',NULL,'Trần An','Mai, Vy','NOW_SHOWING'),
(3,'2026-12-01 08:00:00',NULL,'Thành Phố Tương Lai','Cuộc truy tìm bí ẩn trong thành phố.',128,'2026-11-25',NULL,'Nguyễn Bình','Long, Tâm','NOW_SHOWING'),
(4,'2026-12-01 08:00:00',NULL,'Đội Bạn Tí Hon','Phim hoạt hình dành cho gia đình.',92,'2026-11-27',NULL,'Phạm Mai','Bo, Na','NOW_SHOWING'),
(5,'2026-12-01 08:00:00',NULL,'Ngày Cười Vui Vẻ','Những tình huống hài hước bất ngờ.',99,'2026-12-10',NULL,'Vũ Huy','Hà, Nam','COMING_SOON');

INSERT INTO movie_genres(movie_id,genre_id) VALUES (1,1),(2,3),(3,2),(4,4),(5,5);

INSERT INTO cinemas(id,created_at,updated_at,name,address,phone,status) VALUES
(1,'2026-12-01 08:00:00',NULL,'CineTicket Quận 1','TP. Hồ Chí Minh','0280000001','ACTIVE'),
(2,'2026-12-01 08:00:00',NULL,'CineTicket Cầu Giấy','Hà Nội','0240000002','ACTIVE'),
(3,'2026-12-01 08:00:00',NULL,'CineTicket Hải Châu','Đà Nẵng','0236000003','ACTIVE'),
(4,'2026-12-01 08:00:00',NULL,'CineTicket Ninh Kiều','Cần Thơ','0292000004','ACTIVE'),
(5,'2026-12-01 08:00:00',NULL,'CineTicket Biên Hòa','Đồng Nai','0251000005','ACTIVE');

INSERT INTO rooms(id,created_at,updated_at,cinema_id,name,room_type,status) VALUES
(1,'2026-12-01 08:00:00',NULL,1,'Phòng 01','STANDARD','ACTIVE'),
(2,'2026-12-01 08:00:00',NULL,2,'Phòng 01','STANDARD','ACTIVE'),
(3,'2026-12-01 08:00:00',NULL,3,'Phòng 01','IMAX','ACTIVE'),
(4,'2026-12-01 08:00:00',NULL,4,'Phòng 01','STANDARD','ACTIVE'),
(5,'2026-12-01 08:00:00',NULL,5,'Phòng 01','STANDARD','ACTIVE');

INSERT INTO seats(id,created_at,updated_at,room_id,row_label,seat_number,seat_type,active) VALUES
(1,'2026-12-01 08:00:00',NULL,1,'A',1,'STANDARD',b'1'),(2,'2026-12-01 08:00:00',NULL,1,'A',2,'VIP',b'1'),(3,'2026-12-01 08:00:00',NULL,1,'A',3,'STANDARD',b'1'),(4,'2026-12-01 08:00:00',NULL,1,'B',1,'STANDARD',b'1'),(5,'2026-12-01 08:00:00',NULL,1,'B',2,'DOUBLE',b'1'),
(6,'2026-12-01 08:00:00',NULL,2,'A',1,'STANDARD',b'1'),(7,'2026-12-01 08:00:00',NULL,2,'A',2,'VIP',b'1'),(8,'2026-12-01 08:00:00',NULL,2,'A',3,'STANDARD',b'1'),(9,'2026-12-01 08:00:00',NULL,2,'B',1,'STANDARD',b'1'),(10,'2026-12-01 08:00:00',NULL,2,'B',2,'DOUBLE',b'1'),
(11,'2026-12-01 08:00:00',NULL,3,'A',1,'STANDARD',b'1'),(12,'2026-12-01 08:00:00',NULL,3,'A',2,'VIP',b'1'),(13,'2026-12-01 08:00:00',NULL,3,'A',3,'STANDARD',b'1'),(14,'2026-12-01 08:00:00',NULL,3,'B',1,'STANDARD',b'1'),(15,'2026-12-01 08:00:00',NULL,3,'B',2,'DOUBLE',b'1'),
(16,'2026-12-01 08:00:00',NULL,4,'A',1,'STANDARD',b'1'),(17,'2026-12-01 08:00:00',NULL,4,'A',2,'VIP',b'1'),(18,'2026-12-01 08:00:00',NULL,4,'A',3,'STANDARD',b'1'),(19,'2026-12-01 08:00:00',NULL,4,'B',1,'STANDARD',b'1'),(20,'2026-12-01 08:00:00',NULL,4,'B',2,'DOUBLE',b'1'),
(21,'2026-12-01 08:00:00',NULL,5,'A',1,'STANDARD',b'1'),(22,'2026-12-01 08:00:00',NULL,5,'A',2,'VIP',b'1'),(23,'2026-12-01 08:00:00',NULL,5,'A',3,'STANDARD',b'1'),(24,'2026-12-01 08:00:00',NULL,5,'B',1,'STANDARD',b'1'),(25,'2026-12-01 08:00:00',NULL,5,'B',2,'DOUBLE',b'1');

INSERT INTO showtimes(id,created_at,updated_at,movie_id,room_id,start_at,end_at,base_price,status) VALUES
(1,'2026-12-01 08:00:00',NULL,1,1,'2026-12-05 09:00:00','2026-12-05 10:52:00',85000,'AVAILABLE'),
(2,'2026-12-01 08:00:00',NULL,2,2,'2026-12-05 13:30:00','2026-12-05 15:14:00',80000,'AVAILABLE'),
(3,'2026-12-01 08:00:00',NULL,3,3,'2026-12-06 18:00:00','2026-12-06 20:08:00',95000,'AVAILABLE'),
(4,'2026-12-01 08:00:00',NULL,4,4,'2026-12-07 10:15:00','2026-12-07 11:47:00',75000,'AVAILABLE'),
(5,'2026-12-01 08:00:00',NULL,5,5,'2026-12-08 20:00:00','2026-12-08 21:39:00',90000,'AVAILABLE');

INSERT INTO bookings(id,created_at,updated_at,user_id,sold_by_id,showtime_id,customer_name,customer_email,customer_phone,status,total_amount,hold_expires_at) VALUES
(1,'2026-12-01 09:00:00',NULL,4,NULL,1,'Nguyễn An','an@example.com','0911000001','PAID',85000,'2026-12-01 09:10:00'),
(2,'2026-12-01 09:05:00',NULL,NULL,3,2,'Trần Bình','binh@example.com','0911000002','PAID',80000,'2026-12-01 09:15:00'),
(3,'2026-12-01 09:10:00',NULL,5,NULL,3,'Trần Bình','binh@example.com','0911000002','PAID',95000,'2026-12-01 09:20:00'),
(4,'2026-12-01 09:15:00',NULL,NULL,3,4,'Lê Mai',NULL,'0911000003','PAID',75000,'2026-12-01 09:25:00'),
(5,'2026-12-01 09:20:00',NULL,4,NULL,5,'Nguyễn An','an@example.com','0911000001','PAID',90000,'2026-12-01 09:30:00');

INSERT INTO booking_seats(id,created_at,updated_at,booking_id,showtime_id,seat_id,unit_price,hold_status,hold_expires_at) VALUES
(1,'2026-12-01 09:00:00',NULL,1,1,1,85000,'SOLD','2026-12-01 09:10:00'),
(2,'2026-12-01 09:05:00',NULL,2,2,6,80000,'SOLD','2026-12-01 09:15:00'),
(3,'2026-12-01 09:10:00',NULL,3,3,11,95000,'SOLD','2026-12-01 09:20:00'),
(4,'2026-12-01 09:15:00',NULL,4,4,16,75000,'SOLD','2026-12-01 09:25:00'),
(5,'2026-12-01 09:20:00',NULL,5,5,21,90000,'SOLD','2026-12-01 09:30:00');

INSERT INTO payments(id,created_at,updated_at,booking_id,method,amount,status,transaction_ref,paid_at) VALUES
(1,'2026-12-01 09:00:00',NULL,1,'ONLINE',85000,'SUCCESS','TX-DEMO-0001','2026-12-01 09:01:00'),
(2,'2026-12-01 09:05:00',NULL,2,'CASH',80000,'SUCCESS','TX-DEMO-0002','2026-12-01 09:06:00'),
(3,'2026-12-01 09:10:00',NULL,3,'ONLINE',95000,'SUCCESS','TX-DEMO-0003','2026-12-01 09:11:00'),
(4,'2026-12-01 09:15:00',NULL,4,'CARD',75000,'SUCCESS','TX-DEMO-0004','2026-12-01 09:16:00'),
(5,'2026-12-01 09:20:00',NULL,5,'ONLINE',90000,'SUCCESS','TX-DEMO-0005','2026-12-01 09:21:00');

INSERT INTO tickets(id,created_at,updated_at,booking_seat_id,ticket_code,status,issued_at,used_at) VALUES
(1,'2026-12-01 09:00:00',NULL,1,'CT-DEMO-0001','VALID','2026-12-01 09:01:00',NULL),
(2,'2026-12-01 09:05:00',NULL,2,'CT-DEMO-0002','VALID','2026-12-01 09:06:00',NULL),
(3,'2026-12-01 09:10:00',NULL,3,'CT-DEMO-0003','VALID','2026-12-01 09:11:00',NULL),
(4,'2026-12-01 09:15:00',NULL,4,'CT-DEMO-0004','VALID','2026-12-01 09:16:00',NULL),
(5,'2026-12-01 09:20:00',NULL,5,'CT-DEMO-0005','VALID','2026-12-01 09:21:00',NULL);
