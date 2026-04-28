-- ============================================================
-- PROJECT: E-Commerce Customer Behaviour Analysis
-- PURPOSE: Optimized Intermediate Analysis (Light Queries)
-- ============================================================

USE ecommerce_analysis;

-- ============================================================
-- 0. INDEXES (RUN ONCE ONLY)
-- ============================================================

-- CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
-- CREATE INDEX IF NOT EXISTS idx_orders_order    ON orders(order_id);
-- CREATE INDEX IF NOT EXISTS idx_payments_order  ON payments(order_id);

-- ============================================================
-- 1. CUSTOMER SEGMENTATION (Optimized)
-- ============================================================

SELECT 
    CASE 
        WHEN total_orders = 1 THEN 'One-Time Buyer'
        WHEN total_orders BETWEEN 2 AND 3 THEN 'Returning'
        ELSE 'Loyal (4+)'
    END AS segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) AS percentage
FROM (
    SELECT 
        o.customer_id,
        COUNT(*) AS total_orders
    FROM orders o
    GROUP BY o.customer_id
) t
GROUP BY segment
ORDER BY customer_count DESC;

-- ============================================================
-- 2. TOP CUSTOMERS (PRE-AGGREGATION OPTIMIZED)
-- ============================================================

SELECT 
    c.customer_unique_id,
    c.customer_state,
    ROUND(cp.total_spent, 2) AS total_spent
FROM (
    SELECT 
        o.customer_id,
        SUM(p.payment_value) AS total_spent
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.is_invalid = 0
    GROUP BY o.customer_id
) cp
JOIN customers c ON cp.customer_id = c.customer_id
ORDER BY total_spent DESC
LIMIT 100;

-- ============================================================
-- 3. AVERAGE ORDER VALUE (OPTIMIZED)
-- ============================================================

SELECT 
    c.customer_unique_id,
    ROUND(cp.total_spent / cp.total_orders, 2) AS avg_order_value
FROM (
    SELECT 
        o.customer_id,
        COUNT(*) AS total_orders,
        SUM(p.payment_value) AS total_spent
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.is_invalid = 0
    GROUP BY o.customer_id
) cp
JOIN customers c ON cp.customer_id = c.customer_id
ORDER BY avg_order_value DESC
LIMIT 10;

-- ============================================================
-- 4. DELIVERY PERFORMANCE BY STATE (LIGHT)
-- ============================================================

SELECT 
    c.customer_state AS state,
    COUNT(*) AS total_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)),1) AS actual_days,
    ROUND(AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp)),1) AS promised_days,
    ROUND(
        AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) -
        AVG(DATEDIFF(o.order_estimated_delivery_date, o.order_purchase_timestamp))
    ,1) AS delay_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
HAVING COUNT(*) > 50
ORDER BY delay_days DESC
LIMIT 10;

-- ============================================================
-- 5. LATE DELIVERY IMPACT ON REVIEWS
-- ============================================================

SELECT 
    CASE 
        WHEN o.is_late_delivery = 1 THEN 'Late'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(*) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM reviews r
JOIN orders o ON r.order_id = o.order_id
GROUP BY delivery_status;

-- ============================================================
-- 6. HIGH VALUE CUSTOMERS (STATE COMPARISON OPTIMIZED)
-- ============================================================

-- Step 1: Customer total spend
WITH customer_spend AS (
    SELECT 
        o.customer_id,
        SUM(p.payment_value) AS total_spent
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.is_invalid = 0
    GROUP BY o.customer_id
),

-- Step 2: State average
state_avg AS (
    SELECT 
        c.customer_state,
        AVG(cs.total_spent) AS avg_state_spend
    FROM customer_spend cs
    JOIN customers c ON cs.customer_id = c.customer_id
    GROUP BY c.customer_state
)

-- Step 3: Compare
SELECT 
    c.customer_unique_id,
    c.customer_state,
    ROUND(cs.total_spent,2) AS total_spent
FROM customer_spend cs
JOIN customers c ON cs.customer_id = c.customer_id
JOIN state_avg sa ON c.customer_state = sa.customer_state
WHERE cs.total_spent > sa.avg_state_spend
ORDER BY total_spent DESC
LIMIT 20;

-- ============================================================
-- 7. TOP STATES BY REVENUE (LIGHT)
-- ============================================================

SELECT 
    c.customer_state,
    ROUND(SUM(p.payment_value),2) AS total_revenue
FROM payments p
JOIN orders o ON p.order_id = o.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE p.is_invalid = 0
GROUP BY c.customer_state
ORDER BY total_revenue DESC
LIMIT 10;

-- ============================================================
-- 8. PRODUCT CATEGORY PERFORMANCE
-- ============================================================

SELECT 
    COALESCE(pr.product_category_name, 'unknown') AS category,
    COUNT(*) AS units_sold,
    ROUND(SUM(oi.price),2) AS revenue,
    ROUND(AVG(oi.price),2) AS avg_price
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;

-- ============================================================
-- 9. FREIGHT COST IMPACT
-- ============================================================

SELECT 
    COALESCE(pr.product_category_name, 'unknown') AS category,
    ROUND(AVG(oi.price),2) AS avg_price,
    ROUND(AVG(oi.freight_value),2) AS avg_freight,
    ROUND(AVG(oi.freight_value)*100 / NULLIF(AVG(oi.price),0),2) AS freight_pct
FROM order_items oi
JOIN products pr ON oi.product_id = pr.product_id
GROUP BY category
ORDER BY freight_pct DESC
LIMIT 10;

-- ============================================================
-- 10. SELLER PERFORMANCE (OPTIMIZED)
-- ============================================================

SELECT 
    oi.seller_id,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price),2) AS total_revenue,
    ROUND(AVG(r.review_score),2) AS avg_rating
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id
JOIN reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY oi.seller_id
HAVING COUNT(*) > 20
ORDER BY total_revenue DESC
LIMIT 20;

-- ============================================================
-- 11. PAYMENT ANALYSIS (LIGHT)
-- ============================================================

SELECT 
    payment_type,
    payment_installments,
    COUNT(*) AS total_orders,
    ROUND(AVG(payment_value),2) AS avg_value,
    ROUND(SUM(payment_value),2) AS total_revenue
FROM payments
WHERE is_invalid = 0
GROUP BY payment_type, payment_installments
ORDER BY total_revenue DESC;