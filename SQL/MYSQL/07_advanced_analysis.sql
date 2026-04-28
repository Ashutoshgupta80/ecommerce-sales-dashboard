-- ============================================================
-- FILE: 06_final_advanced_analysis.sql
-- PURPOSE: Final Advanced SQL (RFM + Window + Business Insights)
-- ============================================================

USE ecommerce_analysis;

-- ============================================================
-- 1. MONTHLY REVENUE + GROWTH + CUMULATIVE
-- ============================================================

WITH monthly AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(p.payment_value) AS revenue
    FROM orders o
    JOIN payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
      AND p.is_invalid = 0
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    month,
    ROUND(revenue,2) AS revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month,
    ROUND(revenue - LAG(revenue) OVER (ORDER BY month),2) AS changes,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) 
        / NULLIF(LAG(revenue) OVER (ORDER BY month),0) * 100
    ,2) AS growth_pct,
    ROUND(SUM(revenue) OVER (ORDER BY month),2) AS cumulative_revenue
FROM monthly;

-- ============================================================
-- 2. SELLER PERFORMANCE (TOP 10%)
-- ============================================================

WITH seller_base AS (
    SELECT
        seller_id,
        SUM(price) AS revenue,
        COUNT(DISTINCT order_id) AS orders
    FROM order_items
    GROUP BY seller_id
),
seller_rank AS (
    SELECT *,
        NTILE(10) OVER (ORDER BY revenue) AS decile
    FROM seller_base
)

SELECT *
FROM seller_rank
WHERE decile = 10
ORDER BY revenue DESC;

-- ============================================================
-- 3. PRODUCT PERFORMANCE (TOP IN CATEGORY)
-- ============================================================

WITH product_sales AS (
    SELECT
        pr.product_id,
        COALESCE(pr.product_category_name,'unknown') AS category,
        SUM(oi.price) AS revenue,
        RANK() OVER (
            PARTITION BY pr.product_category_name
            ORDER BY SUM(oi.price) DESC
        ) AS rank_in_category
    FROM order_items oi
    JOIN products pr ON oi.product_id = pr.product_id
    GROUP BY pr.product_id, pr.product_category_name
)

SELECT *
FROM product_sales
WHERE rank_in_category = 1;

-- ============================================================
-- 4. RFM CUSTOMER SEGMENTATION
-- ============================================================

WITH rfm_base AS (
    SELECT 
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(p.payment_value) AS monetary
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN payments p ON o.order_id = p.order_id
    WHERE o.order_status = 'delivered'
      AND p.is_invalid = 0
    GROUP BY c.customer_unique_id
),
rfm AS (
    SELECT 
        customer_unique_id,
        DATEDIFF(CURDATE(), last_purchase) AS recency,
        frequency,
        monetary
    FROM rfm_base
),
rfm_scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY recency DESC)  AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC)  AS m_score
    FROM rfm
)

SELECT 
    customer_unique_id,
    recency,
    frequency,
    monetary,
    CASE 
        WHEN r_score = 5 AND f_score = 5 AND m_score = 5 THEN 'Champions'
        WHEN r_score >= 4 AND f_score >= 4 THEN 'Loyal Customers'
        WHEN r_score >= 4 THEN 'Potential Loyalists'
        WHEN r_score <= 2 AND f_score <= 2 THEN 'At Risk'
        ELSE 'Others'
    END AS segment
FROM rfm_scores;

-- ============================================================
-- 5. CUSTOMER LIFETIME VALUE (TOP 10)
-- ============================================================

SELECT 
    c.customer_unique_id,
    SUM(p.payment_value) AS lifetime_value
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN payments p ON o.order_id = p.order_id
WHERE p.is_invalid = 0
GROUP BY c.customer_unique_id
ORDER BY lifetime_value DESC
LIMIT 10;

-- ============================================================
-- 6. CUSTOMER RETENTION (NEW vs REPEAT)
-- ============================================================

SELECT 
    CASE 
        WHEN COUNT(DISTINCT o.order_id) = 1 THEN 'New'
        ELSE 'Repeat'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id;

-- ============================================================
-- 7. COHORT ANALYSIS
-- ============================================================

WITH first_purchase AS (
    SELECT 
        customer_id,
        MIN(order_purchase_timestamp) AS first_date
    FROM orders
    GROUP BY customer_id
)

SELECT
    DATE_FORMAT(fp.first_date, '%Y-%m') AS cohort_month,
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
    COUNT(DISTINCT o.customer_id) AS customers
FROM orders o
JOIN first_purchase fp ON o.customer_id = fp.customer_id
GROUP BY 
    DATE_FORMAT(fp.first_date, '%Y-%m'),
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY cohort_month, order_month;

-- ============================================================
-- 8. HIGH VALUE CUSTOMERS AT RISK
-- ============================================================

WITH stats AS (
    SELECT
        c.customer_unique_id,
        SUM(p.payment_value) AS lifetime_value,
        MAX(o.order_purchase_timestamp) AS last_order,
        DATEDIFF(CURDATE(), MAX(o.order_purchase_timestamp)) AS days_since,
        NTILE(5) OVER (ORDER BY SUM(p.payment_value)) AS spend_bucket
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN payments p ON o.order_id = p.order_id
    WHERE p.is_invalid = 0
    GROUP BY c.customer_unique_id
)

SELECT *
FROM stats
WHERE spend_bucket = 5
  AND days_since > 180
ORDER BY lifetime_value DESC;