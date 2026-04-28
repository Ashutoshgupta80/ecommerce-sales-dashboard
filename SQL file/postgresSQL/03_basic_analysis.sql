-- ============================================================
-- FILE: 05_basic_analysis_postgresql.sql
-- PURPOSE: KPI, revenue & trend analysis
-- ============================================================

-- ------------------------------------------------------------
-- 1. CORE KPIs
-- ------------------------------------------------------------

SELECT 
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS total_customers,
    ROUND(SUM(p.payment_value), 2) AS total_revenue,
    ROUND(SUM(p.payment_value) / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN payments p ON o.order_id = p.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.is_invalid = FALSE;


-- ------------------------------------------------------------
-- 2. ORDER STATUS DISTRIBUTION
-- ------------------------------------------------------------

SELECT 
    o.order_status, 
    COUNT(*) AS total_orders
FROM orders o
GROUP BY o.order_status
ORDER BY total_orders DESC;


-- ------------------------------------------------------------
-- 3. MONTHLY SALES TREND
-- ------------------------------------------------------------

SELECT 
    DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_revenue
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE p.is_invalid = FALSE
GROUP BY month
ORDER BY month;


-- ------------------------------------------------------------
-- 4. TOP 10 REVENUE GENERATING PRODUCTS
-- ------------------------------------------------------------

SELECT 
    oi.product_id,
    ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
GROUP BY oi.product_id
ORDER BY revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 5. TOP 10 SELLERS BY REVENUE
-- ------------------------------------------------------------

SELECT 
    oi.seller_id,
    ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 6. TOP PRODUCT CATEGORIES
-- ------------------------------------------------------------

SELECT 
    COALESCE(p.product_category_name, 'unknown') AS category,
    COUNT(oi.product_id) AS total_sales,
    ROUND(SUM(oi.price), 2) AS revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 7. CUSTOMER PURCHASE FREQUENCY
-- ------------------------------------------------------------

SELECT 
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
ORDER BY total_orders DESC
LIMIT 10;


-- ------------------------------------------------------------
-- 8. LATE DELIVERY ANALYSIS
-- ------------------------------------------------------------

-- Distribution
SELECT 
    o.is_late_delivery,
    COUNT(*) AS total_orders
FROM orders o
GROUP BY o.is_late_delivery;

-- Percentage
SELECT 
    ROUND(
        (COUNT(*) FILTER (WHERE o.is_late_delivery = TRUE) * 100.0) 
        / COUNT(*), 2
    ) AS late_delivery_percentage
FROM orders o;


-- ------------------------------------------------------------
-- 9. PAYMENT METHOD ANALYSIS
-- ------------------------------------------------------------

SELECT 
    p.payment_type,
    COUNT(*) AS total_transactions,
    ROUND(SUM(p.payment_value), 2) AS total_revenue
FROM payments p
WHERE p.is_invalid = FALSE
GROUP BY p.payment_type
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 10. AVERAGE DELIVERY TIME
-- ------------------------------------------------------------

SELECT 
    ROUND(
        AVG(
            EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) 
            / 86400
        ), 2
    ) AS avg_delivery_days
FROM orders o
WHERE o.order_delivered_customer_date IS NOT NULL;