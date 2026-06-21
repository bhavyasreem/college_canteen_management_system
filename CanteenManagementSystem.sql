CREATE DATABASE college_canteen_db;
USE college_canteen_db;
CREATE TABLE Students (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(50),
    department VARCHAR(30),
    year INT,
    phone_number VARCHAR(15)
);

CREATE TABLE Categories (
    category_id INT PRIMARY KEY,
    category_name VARCHAR(30)
);

CREATE TABLE Food_Items (
    food_id INT PRIMARY KEY,
    food_name VARCHAR(50),
    category_id INT,
    price DECIMAL(10,2),
    availability BOOLEAN,
    FOREIGN KEY (category_id) REFERENCES Categories(category_id)
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    student_id INT,
    order_date DATE,
    total_amount DECIMAL(10,2),
    status VARCHAR(20),
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);

CREATE TABLE Order_Details (
    order_detail_id INT PRIMARY KEY,
    order_id INT,
    food_id INT,
    quantity INT,
    price DECIMAL(10,2),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (food_id) REFERENCES Food_Items(food_id)
);

CREATE TABLE Payments (
    payment_id INT PRIMARY KEY,
    order_id INT UNIQUE,
    payment_method VARCHAR(20),
    amount DECIMAL(10,2),
    payment_date DATE,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

CREATE TABLE Inventory (
    inventory_id INT PRIMARY KEY,
    item_name VARCHAR(50),
    quantity DECIMAL(10,2),
    unit VARCHAR(20),
    minimum_stock DECIMAL(10,2)
);

CREATE TABLE Suppliers (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(50),
    phone VARCHAR(15),
    address VARCHAR(100)
);

CREATE TABLE Purchases (
    purchase_id INT PRIMARY KEY,
    supplier_id INT,
    purchase_date DATE,
    total_cost DECIMAL(10,2),
    FOREIGN KEY (supplier_id) REFERENCES Suppliers(supplier_id)
);

CREATE TABLE Purchase_Details (
    purchase_detail_id INT PRIMARY KEY,
    purchase_id INT,
    inventory_id INT,
    quantity DECIMAL(10,2),
    cost DECIMAL(10,2),
    FOREIGN KEY (purchase_id) REFERENCES Purchases(purchase_id),
    FOREIGN KEY (inventory_id) REFERENCES Inventory(inventory_id)
);

CREATE TABLE Staff (
    staff_id INT PRIMARY KEY,
    staff_name VARCHAR(50),
    position VARCHAR(30),
    salary DECIMAL(10,2),
    phone VARCHAR(15)
);

CREATE TABLE Feedback (
    feedback_id INT PRIMARY KEY,
    student_id INT,
    rating INT CHECK (rating BETWEEN 1 AND 5),
    comments VARCHAR(200),
    feedback_date DATE,
    FOREIGN KEY (student_id) REFERENCES Students(student_id)
);
INSERT INTO Students VALUES
(1, 'Saran', 'CSE', 3, '9876543210'),
(2, 'Priya', 'AIML', 2, '9876501234'),
(3, 'Rahul', 'ECE', 4, '9876512345');

INSERT INTO Categories VALUES
(1, 'Breakfast'),
(2, 'Lunch'),
(3, 'Snacks'),
(4, 'Beverages'),
(5, 'Desserts');

INSERT INTO Food_Items VALUES
(101, 'Idli', 1, 30, TRUE),
(102, 'Veg Meals', 2, 80, TRUE),
(103, 'Veg Burger', 3, 60, TRUE),
(104, 'Coffee', 4, 20, TRUE),
(105, 'Ice Cream', 5, 40, TRUE);

INSERT INTO Orders VALUES
(1001, 1, '2026-06-21', 140, 'Delivered'),
(1002, 2, '2026-06-21', 100, 'Preparing');

INSERT INTO Order_Details VALUES
(1, 1001, 103, 2, 120),
(2, 1001, 104, 1, 20),
(3, 1002, 102, 1, 80),
(4, 1002, 104, 1, 20);

INSERT INTO Payments VALUES
(501, 1001, 'UPI', 140, '2026-06-21'),
(502, 1002, 'Cash', 100, '2026-06-21');

INSERT INTO Inventory VALUES
(1, 'Rice', 50, 'kg', 10),
(2, 'Milk', 8, 'litres', 10),
(3, 'Bread', 20, 'packets', 5),
(4, 'Coffee Powder', 3, 'kg', 2);

INSERT INTO Suppliers VALUES
(1, 'Fresh Foods Supplier', '9000011111', 'Madanapalle'),
(2, 'Daily Milk Agency', '9000022222', 'Chittoor');

INSERT INTO Purchases VALUES
(201, 1, '2026-06-20', 2500),
(202, 2, '2026-06-20', 900);

INSERT INTO Purchase_Details VALUES
(1, 201, 1, 25, 1500),
(2, 201, 3, 20, 1000),
(3, 202, 2, 20, 900);

INSERT INTO Staff VALUES
(1, 'Kumar', 'Cashier', 18000, '9871111111'),
(2, 'Ravi', 'Chef', 25000, '9872222222'),
(3, 'Anjali', 'Manager', 30000, '9873333333');

INSERT INTO Feedback VALUES
(1, 1, 5, 'Food was good', '2026-06-21'),
(2, 2, 4, 'Service was fast', '2026-06-21');

SELECT * FROM Students;

SELECT * FROM Food_Items
WHERE availability = TRUE;

SELECT o.order_id, s.student_name, o.order_date, o.total_amount, o.status
FROM Orders o
JOIN Students s ON o.student_id = s.student_id;

SELECT od.order_id, f.food_name, od.quantity, od.price
FROM Order_Details od
JOIN Food_Items f ON od.food_id = f.food_id;

SELECT * FROM Inventory
WHERE quantity < minimum_stock;

SELECT payment_method, SUM(amount) AS total_collection
FROM Payments
GROUP BY payment_method;

SELECT order_date, SUM(total_amount) AS daily_sales
FROM Orders
GROUP BY order_date;

SELECT MONTH(order_date) AS month, SUM(total_amount) AS monthly_sales
FROM Orders
GROUP BY MONTH(order_date);

SELECT f.food_name, SUM(od.quantity) AS total_quantity_sold
FROM Order_Details od
JOIN Food_Items f ON od.food_id = f.food_id
GROUP BY f.food_name
ORDER BY total_quantity_sold DESC;

CREATE VIEW order_summary_view AS
SELECT 
    o.order_id,
    s.student_name,
    o.order_date,
    o.total_amount,
    o.status
FROM Orders o
JOIN Students s ON o.student_id = s.student_id;

CREATE VIEW low_stock_view AS
SELECT *
FROM Inventory
WHERE quantity < minimum_stock;

CREATE VIEW sales_report_view AS
SELECT 
    order_date,
    COUNT(order_id) AS total_orders,
    SUM(total_amount) AS total_sales
FROM Orders
GROUP BY order_date;

DELIMITER //

CREATE PROCEDURE GetAllFoodItems()
BEGIN
    SELECT * FROM Food_Items;
END //

CREATE PROCEDURE GetOrdersByStudent(IN sid INT)
BEGIN
    SELECT *
    FROM Orders
    WHERE student_id = sid;
END //

CREATE PROCEDURE GetDailySales(IN sales_date DATE)
BEGIN
    SELECT order_date, SUM(total_amount) AS total_sales
    FROM Orders
    WHERE order_date = sales_date
    GROUP BY order_date;
END //

CREATE PROCEDURE CheckLowStock()
BEGIN
    SELECT *
    FROM Inventory
    WHERE quantity < minimum_stock;
END //

DELIMITER ;

CALL GetAllFoodItems();

CALL GetOrdersByStudent(1);

CALL GetDailySales('2026-06-21');

CALL CheckLowStock();
