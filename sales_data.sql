-- SQL Sales Data Analysis
-- Author: Fatma Hammami
-- Date: April 17, 2026

-- 1. Create Database (if not exists) and use it
-- CREATE DATABASE IF NOT EXISTS sales_db;
-- USE sales_db;

-- 2. Create Tables

-- Customers Table
CREATE TABLE IF NOT EXISTS Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50),
    country VARCHAR(50)
);

-- Products Table
CREATE TABLE IF NOT EXISTS Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100),
    category VARCHAR(50),
    price DECIMAL(10, 2),
    cost DECIMAL(10, 2)
);

-- Orders Table
CREATE TABLE IF NOT EXISTS Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    order_date DATE,
    total_amount DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- Order_Items Table (Junction table for Orders and Products)
CREATE TABLE IF NOT EXISTS Order_Items (
    order_item_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT,
    price_at_sale DECIMAL(10, 2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- 3. Insert Sample Data

-- Insert into Customers
INSERT INTO Customers (first_name, last_name, email, city, country) VALUES
("Alice", "Smith", "alice.smith@example.com", "Paris", "France"),
("Bob", "Johnson", "bob.j@example.com", "Lyon", "France"),
("Charlie", "Brown", "charlie.b@example.com", "London", "UK"),
("Diana", "Prince", "diana.p@example.com", "Berlin", "Germany"),
("Eve", "Davis", "eve.d@example.com", "Paris", "France");

-- Insert into Products
INSERT INTO Products (product_name, category, price, cost) VALUES
("Laptop", "Electronics", 1200.00, 800.00),
("Mouse", "Electronics", 25.00, 10.00),
("Keyboard", "Electronics", 75.00, 30.00),
("Desk Chair", "Furniture", 150.00, 70.00),
("Monitor", "Electronics", 300.00, 150.00),
("Notebook", "Office Supplies", 5.00, 2.00);

-- Insert into Orders
INSERT INTO Orders (customer_id, order_date, total_amount) VALUES
(1, "2025-01-10", 1275.00),
(2, "2025-01-15", 150.00),
(1, "2025-02-20", 305.00),
(3, "2025-03-01", 75.00),
(4, "2025-03-05", 1200.00),
(5, "2025-04-01", 155.00);

-- Insert into Order_Items
INSERT INTO Order_Items (order_id, product_id, quantity, price_at_sale) VALUES
(1, 1, 1, 1200.00),
(1, 2, 3, 25.00),
(2, 4, 1, 150.00),
(3, 5, 1, 300.00),
(3, 6, 1, 5.00),
(4, 3, 1, 75.00),
(5, 1, 1, 1200.00),
(6, 4, 1, 150.00),
(6, 6, 1, 5.00);

-- 4. Analytical Queries

-- Total Sales and Profit by Month
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    SUM(oi.quantity * oi.price_at_sale) AS total_sales,
    SUM(oi.quantity * (oi.price_at_sale - p.cost)) AS total_profit
FROM Orders o
JOIN Order_Items oi ON o.order_id = oi.order_id
JOIN Products p ON oi.product_id = p.product_id
GROUP BY sales_month
ORDER BY sales_month;

-- Top 5 Selling Products by Quantity
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_quantity_sold
FROM Products p
JOIN Order_Items oi ON p.product_id = oi.product_id
GROUP BY p.product_name
ORDER BY total_quantity_sold DESC
LIMIT 5;

-- Sales by Customer Segment (e.g., by Country)
SELECT
    c.country,
    SUM(o.total_amount) AS total_sales_by_country,
    COUNT(DISTINCT o.customer_id) AS unique_customers
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.country
ORDER BY total_sales_by_country DESC;

-- Customers with Highest Total Spending
SELECT
    c.first_name, c.last_name, c.email,
    SUM(o.total_amount) AS total_spent
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email
ORDER BY total_spent DESC
LIMIT 5;

-- Products with Highest Profit Margin
SELECT
    p.product_name,
    p.category,
    (p.price - p.cost) AS profit_per_unit,
    (p.price - p.cost) / p.price * 100 AS profit_margin_percentage
FROM Products p
ORDER BY profit_margin_percentage DESC
LIMIT 5;

-- Daily Sales Trend (using Window Function for Running Total)
SELECT
    order_date,
    SUM(total_amount) AS daily_sales,
    SUM(SUM(total_amount)) OVER (ORDER BY order_date) AS running_total_sales
FROM Orders
GROUP BY order_date
ORDER BY order_date;

-- Products that have never been ordered
SELECT
    p.product_name,
    p.category
FROM Products p
LEFT JOIN Order_Items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL;
