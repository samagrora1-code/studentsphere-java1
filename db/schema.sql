CREATE DATABASE IF NOT EXISTS studentsphere CHARACTER SET utf8mb4;
USE studentsphere;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(60) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  pass_hash VARCHAR(200) NOT NULL,
  is_admin INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  name VARCHAR(120) NOT NULL,
  category VARCHAR(40) NOT NULL,
  item_type ENUM('Sale','Donation','Exchange') NOT NULL,
  item_condition ENUM('New','Like New','Good') NOT NULL,
  description VARCHAR(1000) NULL,
  price INT NOT NULL DEFAULT 0,
  phone CHAR(10) NULL,
  area VARCHAR(80) NULL,
  lat DOUBLE NULL,
  lng DOUBLE NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE stays (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  name VARCHAR(120) NOT NULL,
  owner_name VARCHAR(80) NULL,
  owner_email VARCHAR(120) NULL,
  area VARCHAR(80) NOT NULL,
  address VARCHAR(200) NULL,
  nearby_college VARCHAR(120) NULL,
  description VARCHAR(1000) NULL,
  nearby_notes VARCHAR(500) NULL,
  maps_link VARCHAR(500) NULL,
  rules VARCHAR(1000) NULL,
  facilities VARCHAR(200) NULL,
  kind VARCHAR(20) NOT NULL,
  rent INT NOT NULL,
  lat DOUBLE NOT NULL,
  lng DOUBLE NOT NULL,
  phone CHAR(10) NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE stay_rooms (
  id INT AUTO_INCREMENT PRIMARY KEY,
  stay_id INT NOT NULL,
  sharing INT NOT NULL,
  rent DECIMAL(10,2) NOT NULL,
  rooms_available INT NOT NULL DEFAULT 0,
  room_description VARCHAR(500) NULL,
  deposit DECIMAL(10,2) NULL,
  deposit_refundable VARCHAR(20) NULL,
  deposit_conditions VARCHAR(300) NULL,
  UNIQUE KEY uq_stay_sharing (stay_id, sharing)
) DEFAULT CHARSET=utf8mb4;

CREATE TABLE photos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  owner_type ENUM('item','stay') NOT NULL,
  owner_id INT NOT NULL,
  room_id INT NULL,
  pos TINYINT NOT NULL DEFAULT 0,
  data MEDIUMBLOB NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_owner (owner_type, owner_id)
) DEFAULT CHARSET=utf8mb4;

-- Sample data (coordinates are approximate)
INSERT INTO items (name, category, item_type, item_condition, price) VALUES
 ('A4 Ruled Notebooks (Pack of 5)', 'Stationery', 'Donation', 'New', 0),
 ('Operating System Concepts (Galvin)', 'Books', 'Sale', 'Like New', 450),
 ('Highlighters and Gel Pen Set', 'Stationery', 'Sale', 'New', 120),
 ('Arduino Uno Starter Kit', 'Electronics', 'Sale', 'Good', 1200);

INSERT INTO stays (name, area, kind, rent, lat, lng) VALUES
 ('Zolo Scholars Nest', 'Koramangala', 'PG Co-ed', 11500, 12.935, 77.624),
 ('Sri Sai Boys PG', 'BTM Layout', 'PG Boys', 7500, 12.916, 77.610),
 ('Stanza Living Oslo House', 'HSR Layout', 'Hostel Girls', 14000, 12.912, 77.645);
