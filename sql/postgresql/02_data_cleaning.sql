-- ============================================================
-- FILE: 04_data_cleaning_postgresql.sql
-- PURPOSE: Data cleaning & preparation
-- ============================================================

-- ------------------------------------------------------------
-- 1. HANDLE NULL VALUES
-- ------------------------------------------------------------

-- Replace NULL/empty review comments
UPDATE reviews
SET review_comment_message = 'No Comment'
WHERE review_comment_message IS NULL 
   OR review_comment_message = '';

-- Replace NULL product categories
UPDATE products
SET product_category_name = 'unknown'
WHERE product_category_name IS NULL;


-- ------------------------------------------------------------
-- 2. STANDARDIZE TEXT DATA
-- ------------------------------------------------------------

UPDATE customers
SET customer_city = LOWER(TRIM(customer_city));

UPDATE sellers
SET seller_city = LOWER(TRIM(seller_city));

UPDATE orders
SET order_status = LOWER(TRIM(order_status));

UPDATE payments
SET payment_type = LOWER(TRIM(payment_type));


-- ------------------------------------------------------------
-- 3. HANDLE INVALID DATA (SAFE APPROACH)
-- ------------------------------------------------------------

-- Add flag column for invalid payments
ALTER TABLE payments 
ADD COLUMN IF NOT EXISTS is_invalid BOOLEAN DEFAULT FALSE;

UPDATE payments
SET is_invalid = TRUE
WHERE payment_value IS NULL OR payment_value < 0;

-- Remove orders with NULL customer_id (critical issue)
DELETE FROM orders
WHERE customer_id IS NULL;

-- Add outlier flag
ALTER TABLE order_items 
ADD COLUMN IF NOT EXISTS is_outlier BOOLEAN DEFAULT FALSE;

UPDATE order_items
SET is_outlier = TRUE
WHERE price > 5000 OR freight_value > 500;


-- ------------------------------------------------------------
-- 4. FIX DATE INCONSISTENCIES
-- ------------------------------------------------------------

UPDATE orders
SET order_delivered_customer_date = NULL
WHERE order_delivered_customer_date < order_purchase_timestamp;

UPDATE orders
SET order_approved_at = NULL
WHERE order_approved_at < order_purchase_timestamp;

UPDATE orders
SET order_delivered_customer_date = NULL
WHERE order_delivered_customer_date < order_delivered_carrier_date;


-- ------------------------------------------------------------
-- 5. FEATURE ENGINEERING
-- ------------------------------------------------------------

-- Late delivery flag
ALTER TABLE orders 
ADD COLUMN IF NOT EXISTS is_late_delivery BOOLEAN DEFAULT FALSE;

UPDATE orders
SET is_late_delivery = TRUE
WHERE order_delivered_customer_date > order_estimated_delivery_date
  AND order_delivered_customer_date IS NOT NULL;


-- ------------------------------------------------------------
-- 6. CATEGORY CLEANING
-- ------------------------------------------------------------

UPDATE products
SET product_category_name = 'unknown'
WHERE product_category_name IN (
    'pc_gamer',
    'portateis_cozinha_e_preparadores_de_alimentos'
);


-- ------------------------------------------------------------
-- 7. CREATE CLEAN ANALYSIS VIEW
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW clean_orders AS
SELECT 
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_customer_date,
    oi.product_id,
    oi.price,
    oi.freight_value,
    p.payment_type,
    p.payment_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered';


-- ------------------------------------------------------------
-- 8. FINAL CHECK
-- ------------------------------------------------------------

SELECT
    (SELECT COUNT(*) FROM customers)   AS total_customers,
    (SELECT COUNT(*) FROM orders)      AS total_orders,
    (SELECT COUNT(*) FROM order_items) AS total_items,
    (SELECT COUNT(*) FROM payments)    AS total_payments,
    (SELECT COUNT(*) FROM products)    AS total_products,
    (SELECT COUNT(*) FROM sellers)     AS total_sellers,
    (SELECT COUNT(*) FROM reviews)     AS total_reviews;

SELECT COUNT(*) AS total_outliers
FROM order_items
WHERE is_outlier = TRUE;