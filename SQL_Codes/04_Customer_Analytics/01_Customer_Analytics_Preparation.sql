

USE olist;


/*
===============================================================================
OLIST E-COMMERCE PROJECT
CUSTOMER ANALYTICS
===============================================================================

Purpose
-------
Prepare customer-level datasets for the Customer Analytics dashboard:
1. Customer acquisition and monthly customer activity
2. Purchase frequency
3. Customer GMV by purchase-frequency group
4. Cohort activity and monthly retention

Existing dependencies
---------------------
The following views are assumed to exist already:
- customer_first_purchase
- monthly_customer_metrics
- orders_analysis

The source tables used are:
- orders
- customers
- order_items



USE olist;


/*=============================================================================
01. CUSTOMER DATA - BASIC REVIEW
=============================================================================*/

-- Inspect the existing first-purchase view.
SELECT *
FROM customer_first_purchase
LIMIT 10;

-- Monthly new customers from the existing first-purchase view.
SELECT
    first_purchase_month,
    COUNT(DISTINCT customer_unique_id) AS new_customers
FROM customer_first_purchase
GROUP BY first_purchase_month
ORDER BY first_purchase_month;

-- Review the existing monthly customer metrics view.
SELECT *
FROM monthly_customer_metrics
ORDER BY purchase_month;


/*=============================================================================
02. PURCHASE FREQUENCY
=============================================================================*/

-- 2.1 Check whether every order maps to a customer_unique_id.
-- Expected result from the earlier validation: 0 unmatched orders.
SELECT
    COUNT(*) AS unmatched_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_unique_id IS NULL;


-- 2.2 Count eligible orders per customer, then group customers by frequency.
-- Uses orders_analysis, which is already at one row per order.
WITH customer_order_frequency AS (
    SELECT
        oa.customer_unique_id,
        COUNT(DISTINCT oa.order_id) AS total_orders
    FROM orders_analysis oa
    WHERE oa.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY oa.customer_unique_id
)
SELECT
    total_orders,
    COUNT(customer_unique_id) AS total_customers
FROM customer_order_frequency
GROUP BY total_orders
ORDER BY total_orders;


-- 2.3 Customer GMV by purchase-frequency group.
-- First aggregate order_items to one row per order to avoid join fanout.
WITH order_item_value AS (
    SELECT
        oi.order_id,
        SUM(oi.price) AS order_gmv
    FROM order_items oi
    GROUP BY oi.order_id
),
customer_value_by_frequency AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oiv.order_gmv) AS customer_gmv
    FROM orders o
    LEFT JOIN customers c
        ON o.customer_id = c.customer_id
    LEFT JOIN order_item_value oiv
        ON o.order_id = oiv.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_unique_id
)
SELECT
    total_orders,
    COUNT(customer_unique_id) AS number_of_customers,
    ROUND(SUM(customer_gmv), 2) AS group_gmv,
    ROUND(
        SUM(customer_gmv) / COUNT(customer_unique_id),
        2
    ) AS avg_gmv_per_eligible_customer,
    ROUND(
        SUM(customer_gmv) * 100.0
        / SUM(SUM(customer_gmv)) OVER (),
        2
    ) AS gmv_contribution_pct
FROM customer_value_by_frequency
GROUP BY total_orders
ORDER BY total_orders;


 /*
 Notes for interpreting 2.3:
 - COUNT(customer_unique_id) includes customers whose item value is NULL.
 - SUM(customer_gmv) ignores NULL values.
 - Therefore avg_gmv_per_eligible_customer divides observed GMV by all
   eligible customers in the frequency group. Item-value coverage is not
   complete for every customer; retain NULL rather than converting it to zero.
 */


/*=============================================================================
03. FIRST ELIGIBLE PURCHASE
=============================================================================*/

-- Create one record per customer, based only on eligible orders.
-- This ensures cohort month and repeat-purchase eligibility use the same
-- order-status definition.
CREATE OR REPLACE VIEW customer_first_eligible_purchase AS
SELECT
    c.customer_unique_id,
    MIN(o.order_purchase_timestamp) AS first_eligible_purchase,
    CAST(DATE_FORMAT(MIN(o.order_purchase_timestamp),'%Y-%m-01') AS DATE) AS first_eligible_purchase_month
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id;


-- Essential validation: one row per eligible customer.
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customer_first_eligible_purchase;


/*=============================================================================
04. CUSTOMER COHORT ACTIVITY
=============================================================================*/

-- One row per customer per calendar month in which they made at least one
-- eligible purchase.
CREATE OR REPLACE VIEW customer_cohort_activity AS
SELECT
    cfep.customer_unique_id,
    cfep.first_eligible_purchase_month,
    CAST(
        DATE_FORMAT(oa.order_purchase_timestamp, '%Y-%m-01')
        AS DATE
    ) AS purchase_month,
    TIMESTAMPDIFF(
        MONTH,
        cfep.first_eligible_purchase_month,
        CAST(DATE_FORMAT(oa.order_purchase_timestamp, '%Y-%m-01')AS DATE)) AS months_elapsed
FROM customer_first_eligible_purchase cfep
LEFT JOIN orders_analysis oa
    ON cfep.customer_unique_id = oa.customer_unique_id
WHERE oa.order_status NOT IN ('canceled', 'unavailable')
GROUP BY
    cfep.customer_unique_id,
    cfep.first_eligible_purchase_month,
    purchase_month,
    months_elapsed;


-- Essential validation: customer count and activity-row count.
SELECT
    COUNT(*) AS total_customer_month_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customer_cohort_activity;



-- Customer Purchase Frequency
CREATE OR REPLACE VIEW customer_purchase_frequency AS
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS eligible_order_count,
    CASE
        WHEN COUNT(DISTINCT o.order_id) = 1 THEN '1 order'
        WHEN COUNT(DISTINCT o.order_id) = 2 THEN '2 orders'
        WHEN COUNT(DISTINCT o.order_id) = 3 THEN '3 orders'
        WHEN COUNT(DISTINCT o.order_id) = 4 THEN '4 orders'
        ELSE '5+ orders'
    END AS frequency_group
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY
    c.customer_unique_id;


/*=============================================================================
05. COHORT RETENTION
=============================================================================*/

-- Calculate cohort size and the number of customers active at each month
-- offset. Month 0 is the first eligible purchase month.
CREATE OR REPLACE VIEW customer_cohort_retention AS
WITH cohort_size AS (
    SELECT
        first_eligible_purchase_month,
        COUNT(DISTINCT customer_unique_id) AS cohort_customers
    FROM customer_cohort_activity
    GROUP BY first_eligible_purchase_month
),
cohort_activity_counts AS (
    SELECT
        first_eligible_purchase_month,
        months_elapsed,
        COUNT(DISTINCT customer_unique_id) AS retained_customers
    FROM customer_cohort_activity
    GROUP BY
        first_eligible_purchase_month,
        months_elapsed
)
SELECT
    cac.first_eligible_purchase_month AS cohort_month,
    cac.months_elapsed,
    cs.cohort_customers,
    cac.retained_customers,
    ROUND(
        cac.retained_customers * 100.0 / cs.cohort_customers,
        2
    ) AS retention_rate
FROM cohort_activity_counts cac
INNER JOIN cohort_size cs
    ON cac.first_eligible_purchase_month = cs.first_eligible_purchase_month;


-- Review the observed cohort-retention records.
SELECT *
FROM customer_cohort_retention
ORDER BY cohort_month, months_elapsed;


/*=============================================================================
06. REPORTING-PERIOD CONTROL
=============================================================================*/

-- Create a control table that stores which reporting months are complete.
-- Completeness is a reporting decision; it cannot be inferred reliably from
-- the maximum order timestamp alone.
CREATE TABLE IF NOT EXISTS reporting_period_control (
    reporting_month DATE PRIMARY KEY,
    is_complete TINYINT(1) NOT NULL,
    completeness_note VARCHAR(255)
);


-- Populate all calendar months found in orders.
-- Every month starts as incomplete (0). Existing rows are left unchanged,
-- so rerunning this statement does not overwrite reviewed completeness flags.
INSERT IGNORE INTO reporting_period_control (
    reporting_month,
    is_complete,
    completeness_note
)
WITH RECURSIVE month_list AS (
    SELECT
        CAST(
            DATE_FORMAT(MIN(order_purchase_timestamp), '%Y-%m-01')
            AS DATE
        ) AS reporting_month
    FROM orders
    UNION ALL
    SELECT DATE_ADD(ml.reporting_month, INTERVAL 1 MONTH)
    FROM month_list ml
    WHERE ml.reporting_month < (
        SELECT CAST(
            DATE_FORMAT(MAX(order_purchase_timestamp), '%Y-%m-01')
            AS DATE
        )
        FROM orders
    )
)
SELECT
    reporting_month,
    0 AS is_complete,
    'Pending completeness review' AS completeness_note
FROM month_list;


-- Review the reporting-period control table.
SELECT
    reporting_month,
    is_complete,
    completeness_note
FROM reporting_period_control
ORDER BY reporting_month;


/*
IMPORTANT MANUAL CONTROL
------------------------
After assessing dataset coverage, update the appropriate months explicitly.
Do not copy an assumed cutoff without supporting evidence.

Example only (do not run until the month has been confirmed complete):

UPDATE reporting_period_control
SET
    is_complete = 1,
    completeness_note = 'Reviewed and confirmed complete'
WHERE reporting_month = 'YYYY-MM-01';
*/


/*=============================================================================
07. COMPLETE COHORT RETENTION MATRIX
=============================================================================*/

-- Build a rectangular cohort matrix, including zero-retention months.
-- The maximum offset is derived from the latest month marked complete in
-- reporting_period_control. Each cohort is shown only through that cutoff.
CREATE OR REPLACE VIEW customer_cohort_retention_matrix AS
WITH RECURSIVE
reporting_period AS (
    SELECT
        MAX(reporting_month) AS reporting_month
    FROM reporting_period_control
    WHERE is_complete = 1
),
max_offset AS (
    SELECT
        TIMESTAMPDIFF(
            MONTH,
            (SELECT MIN(cohort_month)
             FROM customer_cohort_retention),
            rp.reporting_month
        ) AS max_month
    FROM reporting_period rp
),
month_offsets AS (
    SELECT 0 AS months_elapsed
    UNION ALL
    SELECT mo.months_elapsed + 1
    FROM month_offsets mo
    CROSS JOIN max_offset mx
    WHERE mo.months_elapsed < mx.max_month
),
cohorts AS (
    SELECT DISTINCT
        cohort_month,
        cohort_customers
    FROM customer_cohort_retention
)
SELECT
    c.cohort_month,
    mo.months_elapsed,
    c.cohort_customers,
    COALESCE(cr.retained_customers, 0) AS retained_customers,
    COALESCE(cr.retention_rate, 0) AS retention_rate
FROM cohorts c
CROSS JOIN month_offsets mo
LEFT JOIN customer_cohort_retention cr
    ON c.cohort_month = cr.cohort_month
    AND mo.months_elapsed = cr.months_elapsed
CROSS JOIN reporting_period rp
WHERE DATE_ADD(
    c.cohort_month,
    INTERVAL mo.months_elapsed MONTH
) <= rp.reporting_month;


-- Final output for Tableau export.
SELECT *
FROM customer_cohort_retention_matrix
ORDER BY cohort_month, months_elapsed;



/*=============================================================================
08. Monthly Customer Metrics (Eligible Orders)
=============================================================================*/


-- 2.6 Monthly Customer Metrics (Eligible Orders)

CREATE OR REPLACE VIEW monthly_customer_metrics_eligible AS
SELECT
    purchase_month,
    COUNT(DISTINCT customer_unique_id) AS unique_customers,
    COUNT(DISTINCT CASE
        WHEN months_elapsed = 0
        THEN customer_unique_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN months_elapsed > 0
        THEN customer_unique_id
    END) AS returning_customers,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN months_elapsed > 0
            THEN customer_unique_id
        END) 
        / COUNT(DISTINCT customer_unique_id),4) AS returning_customer_rate
FROM customer_cohort_activity
GROUP BY purchase_month
ORDER BY purchase_month;


SELECT *
FROM monthly_customer_metrics_eligible
ORDER BY purchase_month DESC
LIMIT 4;