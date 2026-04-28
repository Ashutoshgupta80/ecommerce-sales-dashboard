-- ============================================================
-- FILE: 03_data_validation.sql
-- PURPOSE: Data quality checks (NO data modification)
-- ============================================================

USE ecommerce_analysis;

-- ------------------------------------------------------------
-- 1. ROW COUNT CHECK (sanity check)
-- ------------------------------------------------------------
SELECT 'customers' AS table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews;

-- ------------------------------------------------------------
-- 2. NULL VALUE CHECK
-- ------------------------------------------------------------

-- Customers
SELECT * FROM customers
WHERE customer_id IS NULL OR customer_unique_id IS NULL;

-- Orders
SELECT * FROM orders
WHERE order_id IS NULL OR customer_id IS NULL;

-- Order Items
SELECT * FROM order_items
WHERE order_id IS NULL OR product_id IS NULL;

-- Payments
SELECT * FROM payments
WHERE order_id IS NULL OR payment_value IS NULL;

-- Reviews
SELECT * FROM reviews
WHERE review_id IS NULL OR review_score IS NULL;

-- ------------------------------------------------------------
-- 3. DUPLICATE CHECK
-- ------------------------------------------------------------

-- Customers duplicate IDs
SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Orders duplicate IDs
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Order Items duplicate (composite key)
SELECT order_id, order_item_id, COUNT(*)
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;

-- ------------------------------------------------------------
-- 4. INVALID VALUE CHECK
-- ------------------------------------------------------------

-- Review score should be between 1–5
SELECT * FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- Negative prices
SELECT * FROM order_items
WHERE price < 0 OR freight_value < 0;

-- Payment value negative
SELECT * FROM payments
WHERE payment_value < 0;

-- ------------------------------------------------------------
-- 5. DATE CONSISTENCY CHECK
-- ------------------------------------------------------------

-- Delivered before purchase (invalid)
SELECT *
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Approved before purchase (invalid)
SELECT *
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

-- ------------------------------------------------------------
-- 6. REFERENTIAL INTEGRITY CHECK (VERY IMPORTANT 🔥)
-- ------------------------------------------------------------

-- Orders with missing customers
SELECT o.*
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items without orders
SELECT oi.*
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Payments without orders
SELECT p.*
FROM payments p
LEFT JOIN orders o ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Reviews without orders
SELECT r.*
FROM reviews r
LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Products not linked to any order
SELECT p.*
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- ------------------------------------------------------------
-- 7. CATEGORY TRANSLATION CHECK
-- ------------------------------------------------------------

-- Missing English translation
SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN category_translation t
ON p.product_category_name = t.product_category_name
WHERE t.product_category_name IS NULL;

-- ------------------------------------------------------------
-- 8. SUMMARY FLAGS (quick overview)
-- ------------------------------------------------------------

SELECT 
    (SELECT COUNT(*) FROM customers) AS total_customers,
    (SELECT COUNT(*) FROM orders) AS total_orders,
    (SELECT COUNT(*) FROM order_items) AS total_items,
    (SELECT COUNT(*) FROM payments) AS total_payments;

-- ------------------------------------------------------------
-- 9. BUSINESS RULE VALIDATION
-- ------------------------------------------------------------

-- Delivered orders must have delivery date
SELECT *
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NULL;

-- Approved date should not be NULL for non-canceled orders
SELECT *
FROM orders
WHERE order_status != 'canceled'
AND order_approved_at IS NULL;

-- ------------------------------------------------------------
-- 10. PAYMENT VALIDATION
-- ------------------------------------------------------------

-- Orders without payment
SELECT o.order_id
FROM orders o
LEFT JOIN payments p ON o.order_id = p.order_id
WHERE p.order_id IS NULL;

-- Payments without orders
SELECT p.*
FROM payments p
LEFT JOIN orders o ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- ------------------------------------------------------------
-- 11. REVENUE CONSISTENCY CHECK
-- ------------------------------------------------------------

SELECT 
    o.order_id,
    ROUND(SUM(oi.price + oi.freight_value),2) AS item_total,
    ROUND(SUM(p.payment_value),2) AS payment_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id
HAVING ABS(item_total - payment_total) > 1;

-- ------------------------------------------------------------
-- 13. TIME LOGIC VALIDATION
-- ------------------------------------------------------------

-- Approved before purchase (invalid)
SELECT *
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

-- Delivered before purchase (invalid)
SELECT *
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Delivered before shipped (invalid)
SELECT *
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date;

-- ------------------------------------------------------------
-- 14. ORDER STATUS VALIDATION
-- ------------------------------------------------------------

SELECT DISTINCT order_status FROM orders;

-- ------------------------------------------------------------
-- 15. CUSTOMER ANALYSIS VALIDATION
-- ------------------------------------------------------------

-- Same user with multiple customer IDs
SELECT customer_unique_id, COUNT(DISTINCT customer_id) AS accounts
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_id) > 1;

-- ------------------------------------------------------------
-- 16. PRODUCT VALIDATION
-- ------------------------------------------------------------

-- Products without category
SELECT *
FROM products
WHERE product_category_name IS NULL;

-- Products not sold
SELECT p.product_id
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;

-- ------------------------------------------------------------
-- 17. OUTLIER DETECTION
-- ------------------------------------------------------------

-- Extremely high price
SELECT *
FROM order_items
WHERE price > 5000;

-- Extremely high freight
SELECT *
FROM order_items
WHERE freight_value > 500;

-- ------------------------------------------------------------
-- 18. DELIVERY PERFORMANCE CHECK
-- ------------------------------------------------------------

-- Orders delivered after estimated date
SELECT *
FROM orders
WHERE order_delivered_customer_date > order_estimated_delivery_date;

-- ------------------------------------------------------------
-- 19. REVIEW VALIDATION
-- ------------------------------------------------------------

-- Reviews without comments but low score (suspicious)
SELECT *
FROM reviews
WHERE review_score <= 2
AND (review_comment_message IS NULL OR review_comment_message = '');

-- ------------------------------------------------------------
-- 20. CATEGORY TRANSLATION VALIDATION
-- ------------------------------------------------------------

SELECT DISTINCT p.product_category_name
FROM products p
LEFT JOIN category_translation t
ON p.product_category_name = t.product_category_name
WHERE t.product_category_name IS NULL;


    