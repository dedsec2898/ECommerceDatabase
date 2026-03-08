-- E-Commerce Database System
-- Developer: Jatin Kumar
-- Database: ecommerce_db

USE ecommerce_db;

-- 1. Users Table
CREATE TABLE users (
    user_id     INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE NOT NULL,
    password    VARCHAR(100) NOT NULL,
    phone       VARCHAR(15),
    address     TEXT,
    role        ENUM('customer', 'admin') DEFAULT 'customer',
    created_at  DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. Categories Table (Self-Referencing)
CREATE TABLE categories (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(100) NOT NULL,
    parent_id     INT DEFAULT NULL,
    FOREIGN KEY (parent_id) REFERENCES categories(category_id)
);

-- 3. Products Table
CREATE TABLE products (
    product_id    INT PRIMARY KEY AUTO_INCREMENT,
    name          VARCHAR(200) NOT NULL,
    description   TEXT,
    price         DECIMAL(10,2) NOT NULL CHECK (price > 0),
    stock         INT DEFAULT 0 CHECK (stock >= 0),
    category_id   INT,
    created_at    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- 4. Orders Table
CREATE TABLE orders (
    order_id      INT PRIMARY KEY AUTO_INCREMENT,
    user_id       INT NOT NULL,
    total_amount  DECIMAL(10,2) NOT NULL,
    status        ENUM('Pending','Processing','Shipped','Delivered','Cancelled') DEFAULT 'Pending',
    order_date    DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- 5. Order Items Table (Composite Key)
CREATE TABLE order_items (
    order_id    INT NOT NULL,
    product_id  INT NOT NULL,
    quantity    INT NOT NULL CHECK (quantity > 0),
    price       DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 6. Payments Table
CREATE TABLE payments (
    payment_id     INT PRIMARY KEY AUTO_INCREMENT,
    order_id       INT NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Cash','Card','UPI','NetBanking') NOT NULL,
    payment_status ENUM('Pending','Completed','Failed') DEFAULT 'Pending',
    payment_date   DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 7. Reviews Table
CREATE TABLE reviews (
    review_id   INT PRIMARY KEY AUTO_INCREMENT,
    user_id     INT NOT NULL,
    product_id  INT NOT NULL,
    rating      INT CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    review_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY unique_review (user_id, product_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 8. Inventory Table
CREATE TABLE inventory (
    inventory_id  INT PRIMARY KEY AUTO_INCREMENT,
    product_id    INT NOT NULL UNIQUE,
    quantity      INT DEFAULT 0,
    last_updated  DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- Sample Data: Categories
INSERT INTO categories (category_name, parent_id) VALUES
('Electronics', NULL),
('Clothing', NULL),
('Mobile Phones', 1),
('Laptops', 1),
('Men', 2),
('Women', 2);

-- Sample Data: Users
INSERT INTO users (name, email, password, phone, role) VALUES
('Jatin Kumar', 'jatin@gmail.com', 'jatin123', '9058795503', 'admin'),
('Rahul Sharma', 'rahul@gmail.com', 'rahul123', '9876543210', 'customer'),
('Priya Singh', 'priya@gmail.com', 'priya123', '9123456789', 'customer');

-- Sample Data: Products
INSERT INTO products (name, price, stock, category_id) VALUES
('iPhone 15', 79999.00, 50, 3),
('Samsung Galaxy S24', 65999.00, 30, 3),
('Dell Laptop', 55000.00, 20, 4),
('HP Pavilion', 48000.00, 15, 4),
('Men T-Shirt', 499.00, 100, 5),
('Women Kurti', 799.00, 80, 6);