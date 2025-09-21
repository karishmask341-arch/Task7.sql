-- 1. Create Legacy Table 

CREATE TABLE legacy_orders (
    order_id INT PRIMARY KEY,
    cust_name VARCHAR(100),
    cust_email VARCHAR(100),
    order_dt VARCHAR(20),     -- stored as text in legacy system
    total_amt VARCHAR(20)     -- stored as text in legacy system
);

-- Insert sample legacy data
INSERT INTO legacy_orders (order_id, cust_name, cust_email, order_dt, total_amt) VALUES
(1, 'Ravi Kumar', 'ravi@example.com', '2025-01-01', '2500.50'),
(2, 'Anita Sharma', 'anita@example.com', '2025-01-03', '4200.00'),
(3, 'Ravi Kumar', 'ravi@example.com', '2025-01-05', '1800.75');

-- 2. Create Normalized Schema

CREATE TABLE Customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE
);

CREATE TABLE Orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    amount DECIMAL(10,2),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- 3. Migration Logic

-- Step 1: Insert distinct customers from legacy table
INSERT INTO Customers (name, email)
SELECT DISTINCT cust_name, cust_email
FROM legacy_orders;

-- Step 2: Insert orders with customer lookup
INSERT INTO Orders (customer_id, order_date, amount)
SELECT c.customer_id,
       STR_TO_DATE(l.order_dt, '%Y-%m-%d'),
       CAST(l.total_amt AS DECIMAL(10,2))
FROM legacy_orders l
JOIN Customers c ON l.cust_email = c.email;

-- 4. Validation Queries
-- Legacy row count
SELECT COUNT(*) AS legacy_count FROM legacy_orders;

-- Normalized counts
SELECT COUNT(*) AS customer_count FROM Customers;
SELECT COUNT(*) AS order_count FROM Orders;

-- Data check
SELECT * FROM Customers;
SELECT * FROM Orders;
