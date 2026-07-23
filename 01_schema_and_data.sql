-- E-commerce sales analysis project
-- tables: customers, products, orders, order_items
-- tested on sqlite, should work on mysql/postgres with minor date function changes

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

-- customers table
CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city          VARCHAR(30),
    signup_date   DATE
);

INSERT INTO customers (customer_id, customer_name, city, signup_date) VALUES
(1,  'Aarav Shah',      'Mumbai',    '2025-01-12'),
(2,  'Priya Nair',      'Pune',      '2025-01-20'),
(3,  'Rohan Mehta',     'Mumbai',    '2025-02-05'),
(4,  'Sneha Kulkarni',  'Nashik',    '2025-02-15'),
(5,  'Vikram Rao',      'Bengaluru', '2025-02-28'),
(6,  'Ananya Iyer',     'Chennai',   '2025-03-03'),
(7,  'Karan Malhotra',  'Delhi',     '2025-03-10'),
(8,  'Ishita Desai',    'Mumbai',    '2025-03-18'),
(9,  'Aditya Verma',    'Pune',      '2025-04-02'),
(10, 'Neha Joshi',      'Bengaluru', '2025-04-10'),
(11, 'Farhan Sheikh',   'Hyderabad', '2025-04-22'),
(12, 'Riya Kapoor',     'Delhi',     '2025-05-01'),
(13, 'Sameer Khan',     'Mumbai',    '2025-05-14'),
(14, 'Divya Menon',     'Chennai',   '2025-05-25'),
(15, 'Arjun Reddy',     'Hyderabad', '2025-06-05');

-- products table
CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50),
    category     VARCHAR(30),
    price        DECIMAL(10,2)
);

INSERT INTO products (product_id, product_name, category, price) VALUES
(101, 'Laptop 14"',        'Electronics', 55000.00),
(102, 'Smartphone X',      'Electronics', 22000.00),
(103, 'Wireless Earbuds',  'Accessories',  2500.00),
(104, 'Smartwatch',        'Electronics', 8500.00),
(105, 'Bluetooth Speaker', 'Accessories',  3200.00),
(106, 'Mechanical Keyboard','Accessories', 4200.00),
(107, 'Wireless Mouse',    'Accessories',  1200.00),
(108, '27" Monitor',       'Electronics', 15500.00),
(109, 'DSLR Camera',       'Electronics', 42000.00),
(110, 'Backpack',          'Accessories',  1800.00);

-- orders table, one row per order
CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT,
    order_date  DATE,
    status      VARCHAR(20),  -- Delivered / Cancelled / Pending
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
(1001, 1,  '2025-01-15', 'Delivered'),
(1002, 2,  '2025-01-25', 'Delivered'),
(1003, 1,  '2025-02-10', 'Delivered'),
(1004, 3,  '2025-02-12', 'Cancelled'),
(1005, 4,  '2025-02-20', 'Delivered'),
(1006, 5,  '2025-03-01', 'Delivered'),
(1007, 6,  '2025-03-08', 'Delivered'),
(1008, 2,  '2025-03-15', 'Pending'),
(1009, 7,  '2025-03-20', 'Delivered'),
(1010, 8,  '2025-03-25', 'Delivered'),
(1011, 3,  '2025-04-02', 'Delivered'),
(1012, 9,  '2025-04-05', 'Delivered'),
(1013, 10, '2025-04-11', 'Cancelled'),
(1014, 1,  '2025-04-18', 'Delivered'),
(1015, 11, '2025-04-25', 'Delivered'),
(1016, 12, '2025-05-02', 'Delivered'),
(1017, 5,  '2025-05-08', 'Delivered'),
(1018, 13, '2025-05-15', 'Delivered'),
(1019, 6,  '2025-05-20', 'Pending'),
(1020, 14, '2025-05-27', 'Delivered'),
(1021, 8,  '2025-06-01', 'Delivered'),
(1022, 15, '2025-06-05', 'Delivered'),
(1023, 2,  '2025-06-10', 'Delivered'),
(1024, 9,  '2025-06-14', 'Delivered'),
(1025, 1,  '2025-06-18', 'Delivered'),
(1026, 12, '2025-06-20', 'Cancelled'),
(1027, 4,  '2025-06-22', 'Delivered'),
(1028, 7,  '2025-06-25', 'Delivered'),
(1029, 3,  '2025-06-27', 'Delivered'),
(1030, 10, '2025-06-29', 'Delivered');

-- order_items - separate table because one order can have multiple products
-- (this is basically a bridge table between orders and products)
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id      INT,
    product_id    INT,
    quantity      INT,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO order_items (order_item_id, order_id, product_id, quantity) VALUES
(1,  1001, 101, 1),
(2,  1001, 107, 1),
(3,  1002, 103, 2),
(4,  1003, 108, 1),
(5,  1004, 102, 1),
(6,  1005, 104, 1),
(7,  1005, 105, 1),
(8,  1006, 101, 1),
(9,  1007, 109, 1),
(10, 1008, 106, 1),
(11, 1009, 102, 1),
(12, 1009, 103, 1),
(13, 1010, 110, 2),
(14, 1011, 105, 1),
(15, 1012, 108, 1),
(16, 1013, 101, 1),
(17, 1014, 104, 1),
(18, 1014, 107, 2),
(19, 1015, 109, 1),
(20, 1016, 103, 3),
(21, 1017, 102, 1),
(22, 1018, 106, 1),
(23, 1019, 105, 1),
(24, 1020, 101, 1),
(25, 1021, 104, 1),
(26, 1022, 108, 1),
(27, 1023, 103, 2),
(28, 1024, 110, 1),
(29, 1025, 102, 1),
(30, 1026, 101, 1),
(31, 1027, 105, 2),
(32, 1028, 109, 1),
(33, 1029, 107, 1),
(34, 1030, 106, 1);
