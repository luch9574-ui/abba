DROP DATABASE IF EXISTS canteen18_8;
-- Tạo database
CREATE DATABASE IF NOT EXISTS canteen18_8;
USE canteen18_8;

-- Xóa bảng nếu đã tồn tại
DROP TABLE IF EXISTS orderitems;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS carts;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

-- Bảng users
CREATE TABLE users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255),
    email VARCHAR(255) UNIQUE,
    password VARCHAR(255),
    role ENUM('admin','client') DEFAULT 'client',
	createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Bảng categories
CREATE TABLE categories (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description VARCHAR(255),
	createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Bảng products
CREATE TABLE products (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    description VARCHAR(255),
    imageUrl VARCHAR(255),
	createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    categoryId INT DEFAULT NULL,
    FOREIGN KEY (categoryId) REFERENCES categories(id) 
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- Bảng carts
CREATE TABLE carts (
    id INT PRIMARY KEY AUTO_INCREMENT,
    quantity INT NOT NULL DEFAULT 1,
	createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    userId INT,
    productId INT,
    FOREIGN KEY (userId) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
    FOREIGN KEY (productId) REFERENCES products(id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- Bảng orders
CREATE TABLE orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    totalAmount DECIMAL(10,2)  NOT NULL DEFAULT 0.00,
    status ENUM('pending','preparing','completed','cancelled') DEFAULT 'pending',
    orderTime DATETIME DEFAULT NULL,
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    userId INT DEFAULT NULL,
    FOREIGN KEY (userId) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
);

-- Bảng orderitems
CREATE TABLE orderitems (
    id INT PRIMARY KEY AUTO_INCREMENT,
    quantity INT NOT NULL,
    unitPrice DECIMAL(10,2) NOT NULL,
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
	updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    orderId INT,
    productId INT,
    FOREIGN KEY (orderId) REFERENCES orders(id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (productId) REFERENCES products(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- Bảng payments
CREATE TABLE payments (
    id INT PRIMARY KEY AUTO_INCREMENT,
    orderId INT NOT NULL,                      
    amount DECIMAL(10,2) NOT NULL,            
    method ENUM('cash','online') NOT NULL,   
    status ENUM('pending','paid','failed') DEFAULT 'pending', 
    transactionId VARCHAR(255),            
    createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (orderId) REFERENCES orders(id) ON DELETE CASCADE ON UPDATE CASCADE
);


-- View doanh thu theo ngày
CREATE OR REPLACE VIEW daily_revenue AS
SELECT 
    DATE(o.createdAt) AS order_date,
    SUM(oi.quantity * oi.unitPrice) AS total_revenue,
    COUNT(DISTINCT o.id) AS total_orders
FROM orderitems oi
JOIN orders o ON oi.orderId = o.id
WHERE o.status = 'completed'
GROUP BY DATE(o.createdAt)
ORDER BY order_date;

-- View doanh thu theo tháng
CREATE OR REPLACE VIEW monthly_revenue AS
SELECT 
    DATE_FORMAT(o.createdAt, '%Y-%m') AS order_month,
    SUM(oi.quantity * oi.unitPrice) AS total_revenue,
    COUNT(DISTINCT o.id) AS total_orders
FROM orderitems oi
JOIN orders o ON oi.orderId = o.id
WHERE o.status = 'completed'
GROUP BY DATE_FORMAT(o.createdAt, '%Y-%m')
ORDER BY order_month;

-- Categories
INSERT INTO categories (name, description)
VALUES
('Đồ uống', 'Các loại nước uống'),
('Đồ ăn', 'Các món ăn chính'),
('Tráng miệng', 'Các loại bánh, chè, đồ ngọt');

-- Products
INSERT INTO products (name, price, description, imageUrl, categoryId)
VALUES
('Cà phê sữa đá', 15000, 'Cà phê rang xay nguyên chất pha với sữa đặc', '/uploads/1755341335951.jpg', 1),
('Trà đào cam sả', 30000, 'Trà đào tươi mát với cam và sả', '/uploads/1755336384968.jpg', 1),
('Bánh mì thịt', 20000, 'Bánh mì kẹp thịt, rau, đồ chua', '/uploads/1755336425154.jpg', 2);

