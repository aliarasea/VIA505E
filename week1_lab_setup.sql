-- =====================================================================
--  Aurora Retail — Week 1 Lab Database
--  Database Management and Big Data · Executive Master's Programme
--  Works on PostgreSQL (recommended). Notes for SQLite at the bottom.
--  Run the whole script once. It is safe to re-run (drops & recreates).
-- =====================================================================

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

-- ---------------------------------------------------------------------
-- 1. CATEGORIES — a small lookup table
-- ---------------------------------------------------------------------
CREATE TABLE categories (
    category_id   INTEGER PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO categories (category_id, category_name) VALUES
    (1, 'Electronics'),
    (2, 'Home & Kitchen'),
    (3, 'Sports & Outdoor'),
    (4, 'Books & Stationery');

-- ---------------------------------------------------------------------
-- 2. PRODUCTS — what we sell
--    Note the FOREIGN KEY: every product must belong to a real category.
-- ---------------------------------------------------------------------
CREATE TABLE products (
    product_id    INTEGER PRIMARY KEY,
    product_name  VARCHAR(80)  NOT NULL,
    category_id   INTEGER      NOT NULL REFERENCES categories (category_id),
    unit_price    NUMERIC(10,2) NOT NULL CHECK (unit_price > 0),
    stock_qty     INTEGER      NOT NULL CHECK (stock_qty >= 0)
);

INSERT INTO products (product_id, product_name, category_id, unit_price, stock_qty) VALUES
    (101, 'Wireless Headphones',        1,  1450.00,  42),
    (102, 'Smart Watch',                1,  3200.00,  18),
    (103, 'Bluetooth Speaker',          1,   890.00,  55),
    (104, 'USB-C Charging Hub',         1,   420.00,   8),
    (105, 'Espresso Machine',           2,  5750.00,  12),
    (106, 'Air Fryer XL',               2,  2980.00,  30),
    (107, 'Ceramic Dinner Set (12 pc)', 2,  1340.00,  25),
    (108, 'Yoga Mat Pro',               3,   380.00,  70),
    (109, 'Trekking Backpack 45L',      3,  1720.00,  15),
    (110, 'Insulated Water Bottle',     3,   290.00,   6),
    (111, 'Data Strategy Handbook',     4,   540.00,  40),
    (112, 'Executive Notebook A5',      4,   160.00, 120);

-- ---------------------------------------------------------------------
-- 3. CUSTOMERS — who buys from us
-- ---------------------------------------------------------------------
CREATE TABLE customers (
    customer_id  INTEGER PRIMARY KEY,
    full_name    VARCHAR(80)  NOT NULL,
    city         VARCHAR(40)  NOT NULL,
    email        VARCHAR(120) NOT NULL UNIQUE,
    signup_date  DATE         NOT NULL
);

INSERT INTO customers (customer_id, full_name, city, email, signup_date) VALUES
    (1001, 'Aylin Demir',    'Ankara',   'aylin.demir@example.com',    '2024-03-12'),
    (1002, 'Mehmet Kaya',    'Istanbul', 'mehmet.kaya@example.com',    '2024-05-30'),
    (1003, 'Sara Chen',      'Istanbul', 'sara.chen@example.com',      '2024-07-08'),
    (1004, 'Marco Rossi',    'Izmir',    'marco.rossi@example.com',    '2024-09-21'),
    (1005, 'Elif Şahin',     'Ankara',   'elif.sahin@example.com',     '2024-11-02'),
    (1006, 'Deniz Arslan',   'Bursa',    'deniz.arslan@example.com',   '2025-01-17'),
    (1007, 'Fatma Yıldız',   'Istanbul', 'fatma.yildiz@example.com',   '2025-02-25'),
    (1008, 'John Miller',    'Antalya',  'john.miller@example.com',    '2025-04-14'),
    (1009, 'Zeynep Koç',     'Ankara',   'zeynep.koc@example.com',     '2025-06-03'),
    (1010, 'Ali Öztürk',     'Izmir',    'ali.ozturk@example.com',     '2025-08-19');

-- ---------------------------------------------------------------------
-- 4. ORDERS — one row per purchase event (the "header")
-- ---------------------------------------------------------------------
CREATE TABLE orders (
    order_id     INTEGER PRIMARY KEY,
    customer_id  INTEGER NOT NULL REFERENCES customers (customer_id),
    order_date   DATE    NOT NULL,
    status       VARCHAR(20) NOT NULL
                 CHECK (status IN ('DELIVERED', 'SHIPPED', 'PROCESSING', 'CANCELLED'))
);

INSERT INTO orders (order_id, customer_id, order_date, status) VALUES
    (5001, 1001, '2025-11-04', 'DELIVERED'),
    (5002, 1002, '2025-11-09', 'DELIVERED'),
    (5003, 1003, '2025-11-15', 'DELIVERED'),
    (5004, 1001, '2025-12-01', 'DELIVERED'),
    (5005, 1005, '2025-12-05', 'DELIVERED'),
    (5006, 1004, '2025-12-11', 'DELIVERED'),
    (5007, 1007, '2025-12-18', 'DELIVERED'),
    (5008, 1002, '2026-01-06', 'DELIVERED'),
    (5009, 1008, '2026-01-14', 'DELIVERED'),
    (5010, 1006, '2026-01-22', 'DELIVERED'),
    (5011, 1003, '2026-02-02', 'DELIVERED'),
    (5012, 1009, '2026-02-10', 'DELIVERED'),
    (5013, 1001, '2026-02-19', 'DELIVERED'),
    (5014, 1010, '2026-03-03', 'DELIVERED'),
    (5015, 1007, '2026-03-12', 'DELIVERED'),
    (5016, 1005, '2026-03-25', 'SHIPPED'),
    (5017, 1002, '2026-04-07', 'SHIPPED'),
    (5018, 1009, '2026-04-16', 'CANCELLED'),
    (5019, 1004, '2026-04-28', 'PROCESSING'),
    (5020, 1003, '2026-05-05', 'PROCESSING');

-- ---------------------------------------------------------------------
-- 5. ORDER_ITEMS — one row per product line inside an order
--    Composite primary key + two foreign keys. This is where the
--    money is: quantity × unit_price = line revenue.
-- ---------------------------------------------------------------------
CREATE TABLE order_items (
    order_id    INTEGER NOT NULL REFERENCES orders (order_id),
    product_id  INTEGER NOT NULL REFERENCES products (product_id),
    quantity    INTEGER NOT NULL CHECK (quantity > 0),
    unit_price  NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (5001, 101, 1, 1450.00),
    (5001, 112, 3,  160.00),
    (5002, 105, 1, 5750.00),
    (5003, 108, 2,  380.00),
    (5003, 110, 1,  290.00),
    (5004, 102, 1, 3200.00),
    (5004, 104, 2,  420.00),
    (5005, 106, 1, 2980.00),
    (5006, 111, 2,  540.00),
    (5007, 101, 1, 1450.00),
    (5007, 103, 1,  890.00),
    (5008, 109, 1, 1720.00),
    (5008, 108, 1,  380.00),
    (5009, 105, 1, 5750.00),
    (5009, 107, 1, 1340.00),
    (5010, 103, 2,  890.00),
    (5011, 102, 1, 3200.00),
    (5012, 112, 5,  160.00),
    (5012, 111, 1,  540.00),
    (5013, 106, 1, 2980.00),
    (5013, 110, 2,  290.00),
    (5014, 101, 2, 1450.00),
    (5015, 107, 1, 1340.00),
    (5015, 108, 1,  380.00),
    (5016, 109, 1, 1720.00),
    (5017, 103, 1,  890.00),
    (5017, 104, 1,  420.00),
    (5018, 112, 2,  160.00),
    (5019, 105, 1, 5750.00),
    (5020, 102, 1, 3200.00),
    (5020, 111, 1,  540.00);

-- ---------------------------------------------------------------------
-- Quick self-check: you should see 4 / 12 / 10 / 20 / 31
-- ---------------------------------------------------------------------
SELECT 'categories'  AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL SELECT 'products',    COUNT(*) FROM products
UNION ALL SELECT 'customers',   COUNT(*) FROM customers
UNION ALL SELECT 'orders',      COUNT(*) FROM orders
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;

-- =====================================================================
--  SQLite notes (if you use SQLite instead of PostgreSQL):
--  1. Run:  PRAGMA foreign_keys = ON;   before the script
--     (SQLite does not enforce foreign keys by default!)
--  2. Everything else in this script works unchanged.
-- =====================================================================
