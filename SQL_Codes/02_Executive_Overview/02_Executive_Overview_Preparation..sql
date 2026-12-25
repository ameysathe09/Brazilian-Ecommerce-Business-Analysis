
USE olist;
-- ============================================================
-- 01. KPI DEVELOPMENT & VALIDATION
-- ============================================================

--  1.1 GROSS MERCHANDISE ORDER VALUE

SELECT o.order_id,o.order_purchase_timestamp ,total_order_value
FROM orders o 
LEFT JOIN 
(SELECT order_id,SUM(price) as total_order_value
FROM order_items 
GROUP BY order_id) oi
ON o.order_id = oi.order_id;

-- 	Total merchandise value across all orders with available item records.

SELECT ROUND(SUM(total_order_value),2)  as total_merchandise_value
FROM orders o 
LEFT JOIN 
(SELECT order_id,SUM(price) as total_order_value
FROM order_items 
GROUP BY order_id) oi
ON o.order_id = oi.order_id;


--  1.2 DELIVERED MERCHANDISE SALES

SELECT o.order_id,o.order_purchase_timestamp ,total_order_value_delivered
FROM orders o 
LEFT JOIN 
(SELECT order_id,SUM(price) as total_order_value_delivered
FROM order_items 
GROUP BY order_id) oi
ON o.order_id = oi.order_id
WHERE o.order_status  = 'delivered';	


-- Total merchandise value for delivered orders.

SELECT ROUND(SUM(total_order_value_delivered),2) AS total_merchandise_value_delivered 
FROM orders o 
LEFT JOIN 
(SELECT order_id,SUM(price) as total_order_value_delivered
FROM order_items 
GROUP BY order_id) oi
ON o.order_id = oi.order_id
WHERE o.order_status  = 'delivered';



-- ============================================================
-- 02. EXECUTIVE OVERVIEW - ANALYTICAL DATASET
-- ============================================================

-- 02.1 ORDERS ANALYSIS VIEW
-- Grain: One row per order

-- ============================================================
-- Older version of Code

-- CREATE OR REPLACE VIEW orders_analysis AS
-- SELECT
--     o.order_id,
--     c.customer_unique_id,
--     o.order_status,
--     o.order_purchase_timestamp,
--     o.order_estimated_delivery_date,
--     o.order_delivered_customer_date,
--     oi.total_order_value
-- FROM orders o
-- LEFT JOIN customers c
--     ON o.customer_id = c.customer_id
-- LEFT JOIN
-- (
--     SELECT
--         order_id,
--         SUM(price) AS total_order_value
--     FROM order_items
--     GROUP BY order_id
-- ) oi
--     ON o.order_id = oi.order_id;


-- ============================================================


-- ============================================================
-- Newer version of Code we included some more columns then our previous code 

CREATE OR REPLACE VIEW orders_analysis AS
SELECT
    o.order_id,
    c.customer_unique_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_approved_at,
    o.order_delivered_carrier_date,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    oi.total_order_value,
    c.customer_city,
    c.customer_state
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
LEFT JOIN
(
    SELECT
        order_id,
        SUM(price) AS total_order_value
    FROM order_items
    GROUP BY order_id
) oi
    ON o.order_id = oi.order_id;



-- ============================================================

-- 02.1.1 Validation of order_analysis view 

-- checking row count and uniqueness
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders
FROM orders_analysis;

-- checking null values 
SELECT
    SUM(customer_unique_id IS NULL) AS missing_customers,
    SUM(total_order_value IS NULL) AS missing_order_values
FROM orders_analysis;

-- Reconcile order_value 
SELECT
    ROUND(SUM(total_order_value), 2) AS total_merchandise_value
FROM orders_analysis;

-- Reconcile order_value for delivered items 
SELECT
    ROUND(SUM(total_order_value), 2) AS delivered_merchandise_sales
FROM orders_analysis
WHERE order_status = 'delivered';


-- overall basic review
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS unique_orders,
    SUM(total_order_value) AS total_gmv
FROM orders_analysis;






-- 02.2 review_analysis view
-- Grain: One row per review
CREATE OR REPLACE VIEW reviews_analysis AS
SELECT
    r.review_id,
    r.order_id,
    r.review_score,
    r.review_creation_date,
    r.review_answer_timestamp,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_status
FROM order_reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id;


-- 02.2.1 Validation of review_analysis

-- row count and uniqueness of review_id
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id) AS unique_reviews
FROM reviews_analysis;


-- Checking missed joined order information

SELECT
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(order_status IS NULL) AS missing_order_status
FROM reviews_analysis;


-- reconcile review scores 
SELECT
    ROUND(AVG(review_score), 2) AS average_review_score,
    SUM(review_score < 3) AS negative_reviews,
    COUNT(review_score) AS total_reviews
FROM reviews_analysis;







-- 02.3 Analysis for average delivery time


-- checking eligible delivered orders


SELECT 
	COUNT(*) as total_eligible_records
FROM orders_analysis 
WHERE order_status = 'delivered' AND order_purchase_timestamp IS NOT NULL and order_delivered_customer_date IS NOT NULL;


-- Checking average delivery time in days 
 
-- SELECT 
-- 	ROUND(SUM(TIMESTAMPDIFF(
--         SECOND, order_purchase_timestamp,order_delivered_customer_date) / 86400.0)/	COUNT(*),2) as avg_delivery_time
-- FROM orders_analysis 
-- WHERE order_status = 'delivered' AND order_purchase_timestamp IS NOT NULL and order_delivered_customer_date IS NOT NULL;

SELECT
    ROUND(AVG(
        TIMESTAMPDIFF(
            SECOND,
            order_purchase_timestamp,
            order_delivered_customer_date
        ) / 86400.0
    ), 2) AS avg_delivery_time_days
FROM orders_analysis
WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL;


-- checking ineligible delivered orders due to missing timestamp in either of columns


SELECT 
	COUNT(*) as total_ineligible_records
FROM orders_analysis 
WHERE order_status = 'delivered' AND (order_purchase_timestamp IS NULL OR order_delivered_customer_date IS  NULL);



-- checking if any delivered orders have delivery date before purchase date 

SELECT
    COUNT(*) AS negative_delivery_records
FROM orders_analysis
WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_delivered_customer_date < order_purchase_timestamp;




-- 02.4 Analysis for On Time delivery rate 

-- eligible delivered orders 
SELECT
	COUNT(*) as total_eligible_delivery_orders
FROM orders_analysis
WHERE order_status ='delivered'
AND order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL;
	
-- On Time Delivery orders
SELECT
	COUNT(*) as total_eligible_delivery_orders,
	SUM(order_delivered_customer_date  <= order_estimated_delivery_date ) as on_time_orders
FROM orders_analysis
WHERE order_status ='delivered'
AND order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL;

-- On Time Delivery rate
SELECT
	COUNT(*) as total_eligible_delivery_orders,
	SUM(order_delivered_customer_date  <= order_estimated_delivery_date ) as on_time_orders,
	(SUM(order_delivered_customer_date  <= order_estimated_delivery_date )/COUNT(*))*100 as on_time_rate
FROM orders_analysis
WHERE order_status ='delivered'
AND order_estimated_delivery_date IS NOT NULL AND order_delivered_customer_date IS NOT NULL;


-- check for incosistent delivery timelines 
SELECT
    COUNT(*) AS invalid_delivery_timelines
FROM orders_analysis
WHERE order_status = 'delivered'
  AND order_purchase_timestamp IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
  AND (
      order_delivered_customer_date < order_purchase_timestamp
      OR order_estimated_delivery_date < order_purchase_timestamp
  );


-- 02.5 Customer KPI

SELECT
	COUNT(DISTINCT oa.customer_unique_id ) as unique_customers,
	COUNT(DISTINCT oa.order_id) as unique_order_id,
	SUM(oa.customer_unique_id  IS NULL) as missing_customer_unique_id
FROM orders_analysis oa 


-- Repeat customer rate

SELECT 
	COUNT(*) as total_customers,
	SUM(CASE WHEN orders_per_customers > 1 THEN 1 ELSE 0 END) as multiple_order_customer ,
	(SUM(CASE WHEN orders_per_customers > 1 THEN 1 ELSE 0 END)/COUNT(*))*100 as repeat_customer_rate
FROM(
SELECT
	oa.customer_unique_id,
	COUNT(oa.order_id ) as orders_per_customers
FROM orders_analysis oa 
GROUP BY oa.customer_unique_id 
) t
;
