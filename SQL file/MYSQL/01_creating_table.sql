-- ============================================================
-- PROJECT: E-Commerce Customer Behaviour Analysis
-- Author : Ashutosh Gupta
-- PostgreSQL Version
-- ============================================================

-- STEP 1: Create Database (Run separately)
-- CREATE DATABASE ecommerce_analysis;

-- Connect to DB before running below:
-- \c ecommerce_analysis;

-- ─────────────────────────────────────────
-- STEP 2: Create Tables
-- ─────────────────────────────────────────

CREATE TABLE IF NOT EXISTS customers (
    customer_id           VARCHAR(50) PRIMARY KEY,
    customer_unique_id    VARCHAR(50),
    customer_zip_code     VARCHAR(10),
    customer_city         VARCHAR(100),
    customer_state        VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS orders (
    order_id                        VARCHAR(50) PRIMARY KEY,
    customer_id                     VARCHAR(50),
    order_status                    VARCHAR(30),
    order_purchase_timestamp        TIMESTAMP,
    order_approved_at               TIMESTAMP,
    order_delivered_carrier_date    TIMESTAMP,
    order_delivered_customer_date   TIMESTAMP,
    order_estimated_delivery_date   TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_id            VARCHAR(50),
    order_item_id       INT,
    product_id          VARCHAR(50),
    seller_id           VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10,2),
    freight_value       NUMERIC(10,2),
    PRIMARY KEY (order_id, order_item_id)
);

CREATE TABLE IF NOT EXISTS payments (
    order_id                VARCHAR(50),
    payment_sequential      INT,
    payment_type            VARCHAR(30),
    payment_installments    INT,
    payment_value           NUMERIC(10,2)
);

CREATE TABLE IF NOT EXISTS products (
    product_id                  VARCHAR(50) PRIMARY KEY,
    product_category_name       VARCHAR(100),
    product_name_length         INT,
    product_description_length  INT,
    product_photos_qty          INT,
    product_weight_g            INT,
    product_length_cm           INT,
    product_height_cm           INT,
    product_width_cm            INT
);

CREATE TABLE IF NOT EXISTS sellers (
    seller_id           VARCHAR(50) PRIMARY KEY,
    seller_zip_code     VARCHAR(10),
    seller_city         VARCHAR(100),
    seller_state        VARCHAR(5)
);

CREATE TABLE IF NOT EXISTS reviews (
    review_id               VARCHAR(50),
    order_id                VARCHAR(50),
    review_score            INT,
    review_comment_title    VARCHAR(255),
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- ─────────────────────────────────────────
-- STEP 3: Data Quality Checks
-- ─────────────────────────────────────────

-- NULL checks
SELECT 'orders' AS table_name,
       SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END) AS null_order_id,
       SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS null_customer_id,
       SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END) AS null_purchase_ts
FROM orders;

-- Duplicate order_ids
SELECT order_id, COUNT(*) AS count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Missing delivery dates
SELECT order_status, COUNT(*) AS count
FROM orders
WHERE order_delivered_customer_date IS NULL
GROUP BY order_status
ORDER BY count DESC;

-- Invalid payments
SELECT COUNT(*) AS suspicious_payments
FROM payments
WHERE payment_value <= 0;

-- Invalid review scores
SELECT COUNT(*) AS invalid_scores
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- ─────────────────────────────────────────
-- STEP 4: Data Cleaning
-- ─────────────────────────────────────────

-- Remove orphan orders
DELETE FROM orders
WHERE customer_id NOT IN (
    SELECT customer_id FROM customers
);

-- Remove invalid payments
DELETE FROM payments
WHERE payment_value <= 0;

-- Standardize city names
UPDATE customers
SET customer_city = LOWER(TRIM(customer_city));

UPDATE sellers
SET seller_city = LOWER(TRIM(seller_city));

-- Add late delivery flag
ALTER TABLE orders
ADD COLUMN IF NOT EXISTS is_late_delivery BOOLEAN DEFAULT FALSE;

UPDATE orders
SET is_late_delivery = TRUE
WHERE order_delivered_customer_date > order_estimated_delivery_date
  AND order_delivered_customer_date IS NOT NULL;

-- ─────────────────────────────────────────
-- STEP 5: Summary
-- ─────────────────────────────────────────

SELECT
    (SELECT COUNT(*) FROM customers)   AS total_customers,
    (SELECT COUNT(*) FROM orders)      AS total_orders,
    (SELECT COUNT(*) FROM order_items) AS total_items,
    (SELECT COUNT(*) FROM payments)    AS total_payments,
    (SELECT COUNT(*) FROM products)    AS total_products,
    (SELECT COUNT(*) FROM sellers)     AS total_sellers,
    (SELECT COUNT(*) FROM reviews)     AS total_reviews;