SET GLOBAL local_infile = 1;
-- customers_dataset
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, customer_unique_id, customer_zip_code,
 customer_city, customer_state);
 
 -- orders_dataset
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status,
 order_purchase_timestamp, order_approved_at,
 order_delivered_carrier_date,
 order_delivered_customer_date,
 order_estimated_delivery_date);

-- Order Items
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, order_item_id, product_id, seller_id,
 shipping_limit_date, price, freight_value);

-- Payments
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_order_payments_dataset.csv'
INTO TABLE payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, payment_sequential, payment_type,
 payment_installments, payment_value);

-- Products
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_category_name,
 product_name_length, product_description_length,
 product_photos_qty, product_weight_g,
 product_length_cm, product_height_cm, product_width_cm);

-- Sellers
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(seller_id, seller_zip_code, seller_city, seller_state);

-- Reviews
LOAD DATA LOCAL INFILE 'E:/E_commerce/dataset/olist_order_reviews_dataset.csv'
INTO TABLE reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(review_id, order_id, review_score,
 review_comment_title, review_comment_message,
 review_creation_date, review_answer_timestamp);
 
 SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'orders',      COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments',    COUNT(*) FROM payments
UNION ALL
SELECT 'products',    COUNT(*) FROM products
UNION ALL
SELECT 'sellers',     COUNT(*) FROM sellers
UNION ALL
SELECT 'reviews',     COUNT(*) FROM reviews;
