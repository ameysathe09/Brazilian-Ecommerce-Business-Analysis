
USE olist;

-- ============================================================
-- EXECUTIVE OVERVIEW - MONTHLY DATASET
-- Grain: One row per purchase month
-- ============================================================


-- ============================================================
-- 01. MONTHLY ORDER METRICS
-- Grain: One row per purchase month
-- ============================================================

CREATE OR REPLACE VIEW monthly_order_metrics AS
SELECT
    CAST(DATE_FORMAT(order_purchase_timestamp, '%Y-%m-01') AS DATE) AS purchase_month,
    COUNT(order_id) AS number_of_orders,
    SUM(CASE WHEN order_status = 'delivered' THEN 1 ELSE 0 END) AS delivered_orders,
    SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS cancelled_orders,
    ROUND(SUM(total_order_value), 2) AS gross_merchandise_value,
    ROUND(SUM(CASE WHEN order_status = 'delivered' THEN total_order_value ELSE 0 END),2) AS delivered_merchandise_sales,
    SUM(CASE WHEN total_order_value IS NULL THEN 1 ELSE 0 END) AS orders_missing_order_value
FROM orders_analysis
GROUP BY purchase_month;


-- ============================================================
-- 02. CUSTOMER FIRST PURCHASE
-- Grain: One row per unique customer
-- Purpose: Identify each customer's first purchase month
-- ============================================================

CREATE OR REPLACE VIEW customer_first_purchase AS
SELECT
    oa.customer_unique_id,
    MIN(oa.order_purchase_timestamp) AS first_purchase,
    CAST(DATE_FORMAT(MIN(oa.order_purchase_timestamp),'%Y-%m-01') AS DATE) AS first_purchase_month
FROM orders_analysis oa
GROUP BY oa.customer_unique_id;


-- ============================================================
-- 03. MONTHLY CUSTOMER METRICS
-- Grain: One row per purchase month
-- ============================================================

CREATE OR REPLACE VIEW monthly_customer_metrics AS
WITH monthly_customers AS (
    SELECT DISTINCT oa.customer_unique_id,
        CAST(
            DATE_FORMAT(oa.order_purchase_timestamp,'%Y-%m-01') AS DATE) AS purchase_month,
        cfp.first_purchase_month,
        CASE WHEN CAST(DATE_FORMAT(oa.order_purchase_timestamp,'%Y-%m-01') AS DATE) = cfp.first_purchase_month
            THEN 'New'
            ELSE 'Returning'
        END AS customer_classification
    FROM orders_analysis oa
    LEFT JOIN customer_first_purchase cfp
        ON oa.customer_unique_id = cfp.customer_unique_id
)
SELECT
    purchase_month,
    COUNT(customer_unique_id) AS unique_customers,
    SUM(CASE WHEN customer_classification = 'Returning' THEN 1 ELSE 0 END ) AS returning_customers,
    ROUND(SUM(CASE WHEN customer_classification = 'Returning' THEN 1 ELSE 0 END ) * 100.0 / COUNT(customer_unique_id),2) AS returning_customer_rate
FROM monthly_customers
GROUP BY purchase_month
ORDER BY purchase_month ASC;


-- ============================================================
-- 04. VALIDATION: MONTHLY ORDER METRICS
-- ============================================================

-- 4.1 Inspect monthly order metrics

SELECT *
FROM monthly_order_metrics
ORDER BY purchase_month;


-- 4.2 Validate overall order and sales totals

SELECT
    SUM(number_of_orders) AS total_orders,
    SUM(delivered_orders) AS total_delivered_orders,
    SUM(cancelled_orders) AS total_cancelled_orders,
    SUM(gross_merchandise_value) AS gross_merchandise_value,
    SUM(delivered_merchandise_sales) AS delivered_merchandise_sales,
    SUM(orders_missing_order_value) AS orders_missing_order_value
FROM monthly_order_metrics;


-- ============================================================
-- 05. VALIDATION: CUSTOMER METRICS
-- ============================================================

-- 5.1 Inspect monthly customer metrics

SELECT *
FROM monthly_customer_metrics
ORDER BY purchase_month;


-- 5.2 Validate customer-month classification totals

SELECT
    SUM(unique_customers) AS total_monthly_customers,
    SUM(returning_customers) AS total_returning_customer_months,
    SUM(unique_customers - returning_customers) AS total_new_customer_months
FROM monthly_customer_metrics;


-- ============================================================
-- 06. VALIDATION: DATE COVERAGE AND FINAL MONTHS
-- ============================================================

-- 6.1 Check overall date coverage

SELECT
    MIN(order_purchase_timestamp) AS first_order_date,
    MAX(order_purchase_timestamp) AS last_order_date,
    COUNT(*) AS total_orders
FROM orders_analysis;


-- 6.2 Check order and customer counts in final months

SELECT
    CAST(
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m-01')
        AS DATE
    ) AS purchase_month,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM orders_analysis
WHERE order_purchase_timestamp >= '2018-08-01'
GROUP BY purchase_month
ORDER BY purchase_month;


-- 6.3 Investigate order status distribution in final months

SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS purchase_month,
    order_status,
    COUNT(*) AS total_orders
FROM orders_analysis
WHERE order_purchase_timestamp >= '2018-08-01'
GROUP BY
    purchase_month,
    order_status
ORDER BY
    purchase_month,
    order_status;




-- ============================================================
-- 07. MONTHLY DELIVERY METRICS
-- Purpose: Analyse delivery performance and timeliness
-- Grain: One row per purchase month
-- ============================================================


-- 07.1 Initial collection of required data 
	
SELECT
    COUNT(*) AS eligible_delivered_orders,
    ROUND(AVG(TIMESTAMPDIFF(SECOND,order_purchase_timestamp,order_delivered_customer_date) / 86400.0), 2) AS average_delivery_days,
    SUM(order_delivered_customer_date < order_purchase_timestamp) AS negative_delivery_durations,
    SUM(order_delivered_customer_date <= order_estimated_delivery_date) AS on_time_delivery_records,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_delivery_records,
    (SUM(order_delivered_customer_date <= order_estimated_delivery_date)/COUNT(*) )*100 as on_time_delivery_rate    
FROM orders_analysis
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL;




-- 07.2 Creating Monthly delivery metrics View

CREATE OR REPLACE VIEW monthly_delivery_metrics AS
SELECT
	CAST(DATE_FORMAT(order_purchase_timestamp, '%Y-%m-01') AS DATE) AS purchase_month,
    COUNT(*) AS eligible_delivered_orders,
    SUM(TIMESTAMPDIFF(SECOND,order_purchase_timestamp,order_delivered_customer_date) / 86400.0) AS total_delivery_days,
    ROUND(AVG(TIMESTAMPDIFF(SECOND,order_purchase_timestamp,order_delivered_customer_date) / 86400.0), 2) AS average_delivery_days,
    SUM(order_delivered_customer_date < order_purchase_timestamp) AS negative_delivery_durations,
    SUM(order_delivered_customer_date <= order_estimated_delivery_date) AS on_time_delivery_records,
    SUM(order_delivered_customer_date > order_estimated_delivery_date) AS late_delivery_records,
    ROUND(SUM(order_delivered_customer_date <= order_estimated_delivery_date)/COUNT(*) *100,2) as on_time_delivery_rate    
FROM orders_analysis
WHERE order_status = 'delivered'
  AND order_delivered_customer_date IS NOT NULL
  AND order_estimated_delivery_date IS NOT NULL
GROUP BY purchase_month 
ORDER BY purchase_month ASC;

-- Validation of monthly delivery metrics view

SELECT
    SUM(eligible_delivered_orders),
    SUM(on_time_delivery_records),
    SUM(late_delivery_records),
    SUM(negative_delivery_durations),
    ROUND(SUM(total_delivery_days) / SUM(eligible_delivered_orders), 2)
FROM monthly_delivery_metrics;




-- ============================================================
-- 08. MONTHLY REVIEW METRICS
-- Purpose: Analyse Ratings
-- Grain: One row per purchase month
-- ====	========================================================

-- 08.1 Creating the view onthly review

CREATE OR REPLACE VIEW monthly_review_metrics AS
SELECT
	CAST(DATE_FORMAT(ra.order_purchase_timestamp, '%Y-%m-01') AS DATE) AS purchase_month,
	COUNT(ra.review_id ) as total_reviews,
	SUM(ra.review_score ) as sum_of_reviews,
	ROUND(AVG(ra.review_score ),2) AS  avg_review,
	SUM( CASE WHEN ra.review_score < 3 THEN 1 ELSE 0 END) as negative_reviews,
	ROUND(SUM( CASE WHEN ra.review_score < 3 THEN 1 ELSE 0 END) *100/COUNT(ra.review_id ),2) as negative_review_percentage 	
FROM reviews_analysis ra
GROUP BY purchase_month ; 

-- 08.2 reconciling
SELECT
    SUM(total_reviews) AS total_reviews,
    SUM(sum_of_reviews) AS sum_of_review_scores,
    ROUND(
        SUM(sum_of_reviews) / SUM(total_reviews),
        4
    ) AS average_review_score,
    SUM(negative_reviews) AS negative_reviews,
    ROUND(
        SUM(negative_reviews) * 100.0 / SUM(total_reviews),
        2
    ) AS negative_review_percentage
FROM monthly_review_metrics;



-- ============================================================
-- 09. Reviewing all metric views
-- ====	========================================================

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months,
    COUNT(*) - COUNT(DISTINCT purchase_month) AS duplicate_months
FROM monthly_order_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months,
    COUNT(*) - COUNT(DISTINCT purchase_month) AS duplicate_months
FROM monthly_customer_metrics;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months,
    COUNT(*) - COUNT(DISTINCT purchase_month) AS duplicate_months
FROM monthly_delivery_metrics ;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months,
    COUNT(*) - COUNT(DISTINCT purchase_month) AS duplicate_months
FROM monthly_review_metrics;


SELECT
    'monthly_order_metrics' AS dataset,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months
FROM monthly_order_metrics
UNION ALL
SELECT
    'monthly_customer_metrics',
    COUNT(*),
    COUNT(DISTINCT purchase_month)
FROM monthly_customer_metrics
UNION ALL
SELECT
    'monthly_delivery_metrics',
    COUNT(*),
    COUNT(DISTINCT purchase_month)
FROM monthly_delivery_metrics
UNION ALL
SELECT
    'monthly_review_metrics',
    COUNT(*),
    COUNT(DISTINCT purchase_month)
FROM monthly_review_metrics;





-- ============================================================
-- 10. Connecting All Datasets to create final executive overview
-- ====	========================================================

-- 10.1 Creating the combined overview

CREATE OR REPLACE VIEW executive_overview AS
SELECT
    -- Month
    o.purchase_month,
    -- Order metrics
    o.number_of_orders,
    o.delivered_orders,
    o.cancelled_orders,
    o.gross_merchandise_value,
    o.delivered_merchandise_sales,
    o.orders_missing_order_value,
    -- Customer metrics
    c.unique_customers,
    c.returning_customers,
    c.returning_customer_rate,
    -- Delivery metrics
    COALESCE(d.eligible_delivered_orders, 0) AS eligible_delivered_orders,
    COALESCE(d.on_time_delivery_records, 0) AS on_time_delivery_records,
    COALESCE(d.late_delivery_records, 0) AS late_delivery_records,
    d.on_time_delivery_rate,
    d.total_delivery_days,
    d.average_delivery_days,
    -- Review metrics
    r.total_reviews,
    r.sum_of_reviews,
    r.avg_review,
    r.negative_reviews,
    r.negative_review_percentage
FROM monthly_order_metrics o
LEFT JOIN monthly_customer_metrics c
	ON o.purchase_month = c.purchase_month
LEFT JOIN monthly_delivery_metrics d
    ON o.purchase_month = d.purchase_month
LEFT JOIN monthly_review_metrics r
    ON o.purchase_month = r.purchase_month;


-- Reconcilation of data

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT purchase_month) AS distinct_months,
    MIN(purchase_month) AS first_month,
    MAX(purchase_month) AS last_month
FROM executive_overview;

SELECT
    SUM(number_of_orders) AS total_orders,
    SUM(delivered_orders) AS delivered_orders,
    SUM(cancelled_orders) AS cancelled_orders,
    ROUND(SUM(gross_merchandise_value), 2) AS gross_merchandise_value,
    ROUND(SUM(delivered_merchandise_sales), 2) AS delivered_merchandise_sales,
    SUM(unique_customers) AS customer_month_records,
    SUM(returning_customers) AS returning_customer_records,
    SUM(eligible_delivered_orders) AS eligible_delivered_orders,
    SUM(on_time_delivery_records) AS on_time_deliveries,
    SUM(late_delivery_records) AS late_deliveries,
    SUM(total_reviews) AS total_reviews,
    SUM(sum_of_reviews) AS sum_of_review_scores,
    SUM(negative_reviews) AS negative_reviews
FROM executive_overview;

