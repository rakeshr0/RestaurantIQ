
CREATE DATABASE IF NOT EXISTS RestaurantIQ;
USE RestaurantIQ;

SHOW DATABASES;
SELECT DATABASE();
SHOW TABLES;

DESCRIBE products;
DESCRIBE customer_reviews;
DESCRIBE ingredients;
DESCRIBE inventory;
DESCRIBE orders;
DESCRIBE recipe_ingredients;
DESCRIBE sales;
DESCRIBE wastage;

SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM customer_reviews;
SELECT COUNT(*) FROM ingredients;
SELECT COUNT(*) FROM inventory;
SELECT COUNT(*) FROM orders;
SELECT COUNT(*) FROM recipe_ingredients;
SELECT COUNT(*) FROM sales;
SELECT COUNT(*) FROM wastage;

SELECT * FROM orders_clean LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT order_id) AS distinct_orders
FROM orders_clean;

SELECT order_status, COUNT(*) AS total_orders
FROM orders_clean
GROUP BY order_status;

SELECT order_id, COUNT(*)
FROM orders_clean
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_id, product_id, COUNT(*)
FROM sales
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS invalid_sales_orders
FROM sales s
LEFT JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS invalid_sales_products
FROM sales s
LEFT JOIN products p ON s.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT COUNT(*) AS invalid_reviews_orders
FROM customer_reviews cr
LEFT JOIN orders_clean o ON cr.order_id = o.order_id
WHERE o.order_id IS NULL;

SELECT COUNT(*) AS invalid_inventory_ingredients
FROM inventory i
LEFT JOIN ingredients ing ON i.ingredient_id = ing.ingredient_id
WHERE ing.ingredient_id IS NULL;

SELECT COUNT(*) AS invalid_wastage_ingredients
FROM wastage w
LEFT JOIN ingredients ing ON w.ingredient_id = ing.ingredient_id
WHERE ing.ingredient_id IS NULL;

SELECT COUNT(*) AS invalid_recipe_products
FROM recipe_ingredients ri
LEFT JOIN products p ON ri.product_id = p.product_id
WHERE p.product_id IS NULL;

SELECT COUNT(*) AS invalid_recipe_ingredients
FROM recipe_ingredients ri
LEFT JOIN ingredients ing ON ri.ingredient_id = ing.ingredient_id
WHERE ing.ingredient_id IS NULL;

-- OVERALL PERFORMANCE
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(*) AS total_sales_records,
    SUM(s.quantity) AS total_items_sold,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM sales s
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed';

-- MONTHLY REVENUE
SELECT
    DATE_FORMAT(STR_TO_DATE(o.order_date, '%Y-%m-%d'), '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(s.line_total_inr), 2) AS monthly_revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o
JOIN sales s ON o.order_id = s.order_id
WHERE o.order_status = 'Completed'
GROUP BY sales_month
ORDER BY sales_month;

-- CATEGORY PERFORMANCE
SELECT
    p.category,
    COUNT(DISTINCT s.order_id) AS total_orders,
    SUM(s.quantity) AS items_sold,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category
ORDER BY total_revenue DESC;

-- PRODUCT PERFORMANCE
SELECT
    p.product_name,
    p.category,
    SUM(s.quantity) AS total_quantity,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name, p.category
ORDER BY total_revenue DESC;

-- TOP 5 PRODUCTS
SELECT
    p.product_name,
    SUM(s.quantity) AS total_quantity,
    ROUND(SUM(s.line_total_inr), 2) AS revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- ORDER TYPE PERFORMANCE
SELECT
    o.order_type,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(s.line_total_inr), 2) AS revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o
JOIN sales s ON o.order_id = s.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.order_type;

-- PAYMENT METHOD PERFORMANCE
SELECT
    o.payment_method,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(s.line_total_inr), 2) AS revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o
JOIN sales s ON o.order_id = s.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.payment_method;

-- DAYPART PERFORMANCE
SELECT
    o.daypart,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(s.quantity) AS total_items,
    ROUND(SUM(s.line_total_inr), 2) AS revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o
JOIN sales s ON o.order_id = s.order_id
WHERE o.order_status = 'Completed'
GROUP BY o.daypart
ORDER BY revenue DESC;

-- CUSTOMER SATISFACTION
SELECT
    COUNT(*) AS total_reviews,
    ROUND(AVG(rating), 2) AS average_rating,
    SUM(CASE WHEN rating = 5 THEN 1 ELSE 0 END) AS five_star_reviews,
    ROUND(SUM(CASE WHEN rating >= 4 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2) AS positive_percentage,
    ROUND(SUM(CASE WHEN rating = 3 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2) AS neutral_percentage,
    ROUND(SUM(CASE WHEN rating <= 2 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2) AS negative_percentage
FROM customer_reviews;

-- MONTHLY CUSTOMER SATISFACTION
SELECT
    DATE_FORMAT(STR_TO_DATE(review_date, '%Y-%m-%d'), '%Y-%m') AS review_month,
    COUNT(*) AS total_reviews,
    ROUND(AVG(rating), 2) AS average_rating
FROM customer_reviews
GROUP BY review_month
ORDER BY review_month;

-- MONTHLY CANCELLATIONS
SELECT
    DATE_FORMAT(STR_TO_DATE(order_date, '%Y-%m-%d'), '%Y-%m') AS cancellation_month,
    COUNT(*) AS cancelled_orders
FROM orders_clean
WHERE order_status = 'Cancelled'
GROUP BY cancellation_month
ORDER BY cancellation_month;

-- WASTAGE ANALYSIS
SELECT
    COUNT(*) AS total_wastage_records,
    ROUND(SUM(wasted_quantity), 2) AS total_wasted_quantity,
    ROUND(SUM(estimated_wastage_cost_inr), 2) AS total_wastage_cost
FROM wastage;

-- INGREDIENT-WISE WASTAGE
SELECT
    ing.ingredient_name,
    ROUND(SUM(w.wasted_quantity), 2) AS wasted_quantity,
    ROUND(SUM(w.estimated_wastage_cost_inr), 2) AS wastage_cost
FROM wastage w
JOIN ingredients ing ON w.ingredient_id = ing.ingredient_id
GROUP BY ing.ingredient_id, ing.ingredient_name
ORDER BY wastage_cost DESC;

-- OVERALL PERFORMANCE VIEW
CREATE OR REPLACE VIEW vw_overall_performance AS
SELECT
    COUNT(DISTINCT s.order_id) AS total_completed_orders,
    COUNT(*) AS total_sales_records,
    SUM(s.quantity) AS total_items_sold,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT s.order_id), 2) AS average_order_value
FROM sales s
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed';

-- MONTHLY REVENUE VIEW
CREATE OR REPLACE VIEW vw_monthly_revenue AS
SELECT
    DATE_FORMAT(STR_TO_DATE(o.order_date, '%Y-%m-%d'), '%Y-%m') AS order_month,
    COUNT(DISTINCT o.order_id) AS completed_orders,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue,
    ROUND(SUM(s.line_total_inr) /
        COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders_clean o
JOIN sales s ON o.order_id = s.order_id
WHERE o.order_status = 'Completed'
GROUP BY order_month;

-- CATEGORY PERFORMANCE VIEW
CREATE OR REPLACE VIEW vw_category_performance AS
SELECT
    p.category,
    COUNT(DISTINCT s.order_id) AS total_orders,
    SUM(s.quantity) AS total_items_sold,
    ROUND(SUM(s.line_total_inr), 2) AS total_revenue
FROM sales s
JOIN products p ON s.product_id = p.product_id
JOIN orders_clean o ON s.order_id = o.order_id
WHERE o.order_status = 'Completed'
GROUP BY p.category;

-- VERIFY DASHBOARD VIEWS
SELECT * FROM vw_overall_performance;
SELECT * FROM vw_category_performance;
SELECT * FROM vw_customer_satisfaction;
SELECT * FROM vw_daypart_performance;
SELECT * FROM vw_inventory_performance;
SELECT * FROM vw_monthly_cancellations;
SELECT * FROM vw_monthly_revenue;
SELECT * FROM vw_monthly_satisfaction;
SELECT * FROM vw_order_type_performance;
SELECT * FROM vw_payment_performance;
SELECT * FROM vw_product_performance;
SELECT * FROM vw_wastage_performance;

SHOW FULL TABLES WHERE Table_type = 'VIEW';
