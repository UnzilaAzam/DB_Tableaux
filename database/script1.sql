-- Schema

DROP DATABASE IF EXISTS restaurant_db;
CREATE DATABASE restaurant_db;
USE restaurant_db;

-- Customers
CREATE TABLE Customers (
    customer_id   INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    phone         VARCHAR(20),
    password_hash VARCHAR(255)  NOT NULL,
    created_at    DATETIME      DEFAULT NOW()
);

-- Restaurants
CREATE TABLE Restaurants (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(150)  NOT NULL,
    address       VARCHAR(255),
    phone         VARCHAR(20),
    opening_time  TIME,
    closing_time  TIME
);

-- Staff  
CREATE TABLE Staff (
    staff_id      INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT           NOT NULL,
    name          VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  UNIQUE,
    password_hash VARCHAR(255),
    role          ENUM('staff','admin') DEFAULT 'staff',
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id) ON DELETE CASCADE
);

-- Restaurant_Tables
CREATE TABLE Restaurant_Tables (
    table_id      INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id INT           NOT NULL,
    table_number  VARCHAR(10)   NOT NULL,
    capacity      INT           NOT NULL CHECK (capacity > 0),
    location      ENUM('indoor','outdoor','bar') DEFAULT 'indoor',
    status        ENUM('available','reserved','unavailable') DEFAULT 'available',
    UNIQUE KEY uq_restaurant_table (restaurant_id, table_number),
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id) ON DELETE CASCADE
);

-- Reservations
CREATE TABLE Reservations (
    reservation_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_id      INT  NOT NULL,
    table_id         INT  NOT NULL,
    reservation_date DATE NOT NULL,
    reservation_time TIME NOT NULL,
    party_size       INT  NOT NULL CHECK (party_size > 0),
    status           ENUM('pending','confirmed','cancelled','completed','no_show') DEFAULT 'pending',
    special_requests TEXT,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)      ON DELETE CASCADE,
    FOREIGN KEY (table_id)    REFERENCES Restaurant_Tables(table_id) ON DELETE CASCADE
);

-- Menu_Catalog
CREATE TABLE Menu_Catalog (
    item_id     INT AUTO_INCREMENT PRIMARY KEY,
    name        VARCHAR(150)  NOT NULL,
    description TEXT,
    category    VARCHAR(50)
);

-- Restaurant_Menu
CREATE TABLE Restaurant_Menu (
    restaurant_menu_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_id      INT            NOT NULL,
    item_id            INT            NOT NULL,
    price              DECIMAL(8,2)   NOT NULL,
    is_available       TINYINT(1)     DEFAULT 1,
    UNIQUE KEY uq_rest_item (restaurant_id, item_id),
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id)       REFERENCES Menu_Catalog(item_id)      ON DELETE CASCADE
);

-- Orders
-- reservation_id is NULL for walk-in orders (no reservation)
CREATE TABLE Orders (
    order_id       INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT            DEFAULT NULL,
    customer_id    INT            NOT NULL,
    restaurant_id  INT            NOT NULL,          -- explicit restaurant link (supports walk-ins)
    order_time     DATETIME       DEFAULT NOW(),
    status         ENUM('placed','preparing','served','cancelled') DEFAULT 'placed',
    total_amount   DECIMAL(10,2)  DEFAULT 0.00,
    FOREIGN KEY (reservation_id) REFERENCES Reservations(reservation_id) ON DELETE SET NULL,
    FOREIGN KEY (customer_id)    REFERENCES Customers(customer_id)        ON DELETE CASCADE,
    FOREIGN KEY (restaurant_id)  REFERENCES Restaurants(restaurant_id)    ON DELETE CASCADE
);

-- Order_Items 
CREATE TABLE Order_Items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT          NOT NULL,
    item_id       INT          NOT NULL,
    quantity      INT          NOT NULL CHECK (quantity > 0),
    unit_price    DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)       ON DELETE CASCADE,
    FOREIGN KEY (item_id)  REFERENCES Menu_Catalog(item_id)  ON DELETE CASCADE
);

-- Reviews
CREATE TABLE Reviews (
    review_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT     NOT NULL,
    restaurant_id INT     NOT NULL,
    rating        TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment       TEXT,
    review_date   DATE    DEFAULT (CURRENT_DATE),
    FOREIGN KEY (customer_id)   REFERENCES Customers(customer_id)    ON DELETE CASCADE,
    FOREIGN KEY (restaurant_id) REFERENCES Restaurants(restaurant_id) ON DELETE CASCADE
);

-- Indexes for common queries
CREATE INDEX idx_reservations_date    ON Reservations(reservation_date);
CREATE INDEX idx_reservations_table   ON Reservations(table_id);
CREATE INDEX idx_orders_customer      ON Orders(customer_id);
CREATE INDEX idx_orders_restaurant    ON Orders(restaurant_id);
CREATE INDEX idx_menu_catalog         ON Menu_Catalog(category);
CREATE INDEX idx_rest_menu            ON Restaurant_Menu(restaurant_id);
