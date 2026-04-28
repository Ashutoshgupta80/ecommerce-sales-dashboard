-- ============================================================
-- FILE: 03_data_validation_clean.sql
-- PURPOSE: Data Quality & Validation Checks (READ-ONLY)
-- ============================================================

-- ------------------------------------------------------------
-- 1. ROW COUNT CHECK (Sanity Check)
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
SELECT customer_id, customer_unique_id
FROM customers
WHERE customer_id IS NULL OR customer_unique_id IS NULL;

-- Orders
SELECT order_id, customer_id
FROM orders
WHERE order_id IS NULL OR customer_id IS NULL;

-- Order Items
SELECT order_id, product_id
FROM order_items
WHERE order_id IS NULL OR product_id IS NULL;

-- Payments
SELECT order_id, payment_value
FROM payments
WHERE order_id IS NULL OR payment_value IS NULL;

-- Reviews
SELECT review_id, review_score
FROM reviews
WHERE review_id IS NULL OR review_score IS NULL;


-- ------------------------------------------------------------
-- 3. DUPLICATE CHECK
-- ------------------------------------------------------------

-- Customers duplicate IDs
SELECT customer_id, COUNT(*) AS duplicate_count
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Orders duplicate IDs
SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- Order Items duplicate (composite key)
SELECT order_id, order_item_id, COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_id, order_item_id
HAVING COUNT(*) > 1;


-- ------------------------------------------------------------
-- 4. INVALID VALUE CHECK
-- ------------------------------------------------------------

-- Review score outside 1–5
SELECT review_id, review_score
FROM reviews
WHERE review_score NOT BETWEEN 1 AND 5;

-- Negative price or freight
SELECT order_id, price, freight_value
FROM order_items
WHERE price < 0 OR freight_value < 0;

-- Negative payment value
SELECT order_id, payment_value
FROM payments
WHERE payment_value < 0;


-- ------------------------------------------------------------
-- 5. DATE CONSISTENCY CHECK
-- ------------------------------------------------------------

-- Delivered before purchase
SELECT order_id
FROM orders
WHERE order_delivered_customer_date < order_purchase_timestamp;

-- Approved before purchase
SELECT order_id
FROM orders
WHERE order_approved_at < order_purchase_timestamp;

-- Delivered before shipped
SELECT order_id
FROM orders
WHERE order_delivered_customer_date < order_delivered_carrier_date;


-- ------------------------------------------------------------
-- 6. REFERENTIAL INTEGRITY CHECK
-- ------------------------------------------------------------

-- Orders with missing customers
SELECT o.order_id
FROM orders o
LEFT JOIN customers c 
ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Order items without orders
SELECT oi.order_id
FROM order_items oi
LEFT JOIN orders o 
ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Payments without orders
SELECT p.order_id
FROM payments p
LEFT JOIN orders o 
ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Reviews without orders
SELECT r.order_id
FROM reviews r
LEFT JOIN orders o 
ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- ------------------------------------------------------------
-- 7. BUSINESS RULE VALIDATION
-- ------------------------------------------------------------

-- Delivered orders must have delivery date
SELECT order_id
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NULL;

-- Non-canceled orders must have approval date
SELECT order_id
FROM orders
WHERE order_status != 'canceled'
AND order_approved_at IS NULL;


-- ------------------------------------------------------------
-- 8. PAYMENT VALIDATION
-- ------------------------------------------------------------

-- Orders without payment
SELECT o.order_id
FROM orders o
LEFT JOIN payments p 
ON o.order_id = p.order_id
WHERE p.order_id IS NULL;


-- ------------------------------------------------------------
-- 9. REVENUE CONSISTENCY CHECK
-- ------------------------------------------------------------

SELECT 
    o.order_id,
    ROUND(SUM(oi.price + oi.freight_value),2) AS item_total,
    ROUND(SUM(p.payment_value),2) AS payment_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN payments p ON o.order_id = p.order_id
GROUP BY o.order_id
HAVING ABS(
    SUM(oi.price + oi.freight_value) - SUM(p.payment_value)
) > 1;


-- ------------------------------------------------------------
-- 10. ORDER STATUS CHECK
-- ------------------------------------------------------------

SELECT DISTINCT order_status
FROM orders;


-- ------------------------------------------------------------
-- 11. CUSTOMER VALIDATION
-- ------------------------------------------------------------

-- Same user with multiple accounts
SELECT customer_unique_id, COUNT(DISTINCT customer_id) AS account_count
FROM customers
GROUP BY customer_unique_id
HAVING COUNT(DISTINCT customer_id) > 1;


-- ------------------------------------------------------------
-- 12. PRODUCT VALIDATION
-- ------------------------------------------------------------

-- Products without category
SELECT product_id
FROM products
WHERE product_category_name IS NULL;

-- Products not sold
SELECT p.product_id
FROM products p
LEFT JOIN order_items oi 
ON p.product_id = oi.product_id
WHERE oi.product_id IS NULL;


-- ------------------------------------------------------------
-- 13. OUTLIER DETECTION
-- ------------------------------------------------------------

-- High price outliers
SELECT order_id, price
FROM order_items
WHERE price > 5000;

-- High freight outliers
SELECT order_id, freight_value
FROM order_items
WHERE freight_value > 500;


-- ------------------------------------------------------------
-- 14. DELIVERY PERFORMANCE CHECK
-- ------------------------------------------------------------

SELECT order_id
FROM orders
WHERE order_delivered_customer_date > order_estimated_delivery_date;


-- ------------------------------------------------------------
-- 15. REVIEW VALIDATION
-- ------------------------------------------------------------

-- Low rating without comments
SELECT review_id, review_score
FROM reviews
WHERE review_score <= 2
AND (review_comment_message IS NULL OR review_comment_message = '');