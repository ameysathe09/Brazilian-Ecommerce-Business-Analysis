USE olist;

/*
===============================================================================
OLIST E-COMMERCE PROJECT
PAYMENTS ANALYTICS
===============================================================================

Purpose
-------
Prepare and validate payment-level and order-level datasets for the Payments
Analytics dashboard.

Business questions
------------------
1. Which payment methods are most commonly used by customers?
2. Which payment methods contribute the most to total payment value?
3. How do customers use credit-card instalments?
4. How does payment behaviour change over time?

Existing dependencies
---------------------
- orders_analysis

Source tables
-------------
- orders
- order_payments

Grain
-----
- Payment-level analysis: one row per payment record.
- Order-level analysis: one row per order_id, with payment records aggregated
  before joining to avoid row multiplication.

Important notes
---------------
- payment_sequential identifies the sequence of payment records within an
  order; it is not the instalment number.
- payment_installments describes the instalment count associated with an
  individual payment record.
- Monthly trends use order_purchase_timestamp as the time reference because
  order_payments does not contain an actual payment timestamp.
- Payment value is not the same as GMV or recognised revenue.

===============================================================================
*/


/*=============================================================================
01. BASIC REVIEW — PAYMENT TABLE
=============================================================================*/

-- 1.1 Payment record count by payment method

SELECT
    op.payment_type,
    COUNT(*) AS payment_records
FROM order_payments op
GROUP BY op.payment_type;


-- 1.2 Compare payment records with distinct orders

SELECT
    COUNT(op.order_id) AS total_order_references,
    COUNT(DISTINCT op.order_id) AS unique_orders,
    COUNT(*) AS total_payment_records
FROM order_payments op;


-- 1.3 Count unique orders by payment method

SELECT
    op.payment_type,
    COUNT(DISTINCT op.order_id) AS unique_orders
FROM order_payments op
GROUP BY op.payment_type;


/*=============================================================================
02. MULTIPLE PAYMENT RECORDS & PAYMENT SEQUENCE
=============================================================================*/

-- 2.1 Count orders with more than one payment record

SELECT
    COUNT(*) AS orders_with_multiple_payment_records
FROM
(
    SELECT
        op.order_id,
        COUNT(*) AS num_payment_records
    FROM order_payments op
    GROUP BY op.order_id
) t
WHERE t.num_payment_records > 1;


-- 2.2 Count orders with more than one distinct payment method

SELECT
    COUNT(*) AS orders_with_multiple_payment_methods
FROM
(
    SELECT
        op.order_id,
        COUNT(DISTINCT op.payment_type) AS distinct_payment_methods
    FROM order_payments op
    GROUP BY op.order_id
) t
WHERE t.distinct_payment_methods > 1;


-- 2.3 Review the payment_sequential distribution
-- Note: payment_sequential is the sequence of payment records within an order.

SELECT
    op.payment_sequential,
    COUNT(*) AS records_per_sequence
FROM order_payments op
GROUP BY op.payment_sequential
ORDER BY op.payment_sequential;


/*=============================================================================
03. PAYMENT INSTALLMENT DATA ASSESSMENT
=============================================================================*/

-- 3.1 Review the distribution of payment_installments

SELECT
    op.payment_installments,
    COUNT(*) AS payment_records
FROM order_payments op
GROUP BY op.payment_installments
ORDER BY op.payment_installments;


/*=============================================================================
04. PAYMENT VALUE ANALYSIS
=============================================================================*/

-- 4.1 Payment value statistics and contribution by payment method

SELECT
    op.payment_type,
    ROUND(MIN(op.payment_value), 2) AS min_payment_value,
    ROUND(MAX(op.payment_value), 2) AS max_payment_value,
    ROUND(AVG(op.payment_value), 2) AS avg_payment_value,
    ROUND(SUM(op.payment_value), 2) AS total_payment_value,
    ROUND(
        SUM(op.payment_value)
        / SUM(SUM(op.payment_value)) OVER (),
        4
    ) AS payment_value_share
FROM order_payments op
GROUP BY op.payment_type;


-- 4.2 Payment value statistics by payment method, including median

WITH payment_ranked AS
(
    SELECT
        op.payment_type,
        op.payment_value,
        ROW_NUMBER() OVER (
            PARTITION BY op.payment_type
            ORDER BY op.payment_value
        ) AS row_num,
        COUNT(*) OVER (
            PARTITION BY op.payment_type
        ) AS total_records
    FROM order_payments op
)
SELECT
    payment_type,
    ROUND(MIN(payment_value), 2) AS min_payment_value,
    ROUND(MAX(payment_value), 2) AS max_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value,
    ROUND(
        AVG(
            CASE
                WHEN row_num IN (
                    FLOOR((total_records + 1) / 2),
                    CEIL((total_records + 1) / 2)
                )
                THEN payment_value
            END
        ),
        2
    ) AS median_payment_value,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payment_ranked
GROUP BY payment_type;


/*=============================================================================
05. MONTHLY PAYMENT TRENDS
=============================================================================*/

-- 5.1 Create a payment-level dataset with order purchase month
-- Purchase month is used as a proxy because no payment timestamp is available.

SELECT
    op.order_id,
    op.payment_installments,
    op.payment_sequential,
    op.payment_type,
    op.payment_value,
    CAST(
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
        AS DATE
    ) AS purchase_month
FROM order_payments op
LEFT JOIN orders o
    ON op.order_id = o.order_id;


-- 5.1a Validate payment record matching and missing purchase dates

SELECT
    COUNT(*) AS total_payment_records,
    SUM(t.purchase_month IS NULL) AS null_purchase_months
FROM
(
    SELECT
        op.order_id,
        CAST(
            DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
            AS DATE
        ) AS purchase_month
    FROM order_payments op
    LEFT JOIN orders o
        ON op.order_id = o.order_id
) t;


-- 5.2 Aggregate payment activity by purchase month

SELECT
    t.purchase_month,
    COUNT(*) AS total_payment_records,
    ROUND(SUM(t.payment_value), 2) AS total_payment_value,
    ROUND(SUM(t.payment_value) / COUNT(*), 2) AS avg_payment_per_record,
    COUNT(DISTINCT t.order_id) AS unique_orders
FROM
(
    SELECT
        op.order_id,
        op.payment_value,
        CAST(
            DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
            AS DATE
        ) AS purchase_month
    FROM order_payments op
    LEFT JOIN orders o
        ON op.order_id = o.order_id
) t
GROUP BY t.purchase_month
ORDER BY t.purchase_month;


-- 5.3 Aggregate payment activity by purchase month and payment method

SELECT
    t.purchase_month,
    t.payment_type,
    COUNT(*) AS total_payment_records,
    ROUND(SUM(t.payment_value), 2) AS total_payment_value,
    ROUND(SUM(t.payment_value) / COUNT(*), 2) AS avg_payment_per_record,
    SUM(t.payment_value)
        / SUM(SUM(t.payment_value)) OVER (
            PARTITION BY t.purchase_month
        ) AS payment_value_share_per_month,
    COUNT(DISTINCT t.order_id) AS unique_orders
FROM
(
    SELECT
        op.order_id,
        op.payment_type,
        op.payment_value,
        CAST(
            DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
            AS DATE
        ) AS purchase_month
    FROM order_payments op
    LEFT JOIN orders o
        ON op.order_id = o.order_id
) t
GROUP BY
    t.purchase_month,
    t.payment_type
ORDER BY
    t.purchase_month,
    t.payment_type;


-- 5.4 Validate that payment-method shares add up to 1 within each month

SELECT
    t1.purchase_month,
    SUM(t1.payment_value_share_per_month) AS total_share
FROM
(
    SELECT
        t.purchase_month,
        t.payment_type,
        SUM(t.payment_value)
            / SUM(SUM(t.payment_value)) OVER (
                PARTITION BY t.purchase_month
            ) AS payment_value_share_per_month
    FROM
    (
        SELECT
            op.order_id,
            op.payment_type,
            op.payment_value,
            CAST(
                DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
                AS DATE
            ) AS purchase_month
        FROM order_payments op
        LEFT JOIN orders o
            ON op.order_id = o.order_id
    ) t
    GROUP BY
        t.purchase_month,
        t.payment_type
) t1
GROUP BY t1.purchase_month
ORDER BY t1.purchase_month;


/*=============================================================================
06. PAYMENT INSTALLMENT BEHAVIOUR BY PAYMENT METHOD
=============================================================================*/

-- 6.1 Instalment distribution and share within each payment method

SELECT
    op.payment_type,
    op.payment_installments,
    COUNT(*) AS payment_records,
    COUNT(*)
        / SUM(COUNT(*)) OVER (
            PARTITION BY op.payment_type
        ) AS share_within_payment_method
FROM order_payments op
GROUP BY
    op.payment_type,
    op.payment_installments
ORDER BY
    op.payment_type,
    op.payment_installments;


-- 6.2 Single versus multiple instalment share for credit-card payment records
-- Exclude payment_installments = 0 from this comparison.

SELECT
    CASE
        WHEN op.payment_installments = 1 THEN 'Single_Installment'
        WHEN op.payment_installments > 1 THEN 'Multiple_Installments'
    END AS installment_category,
    COUNT(*) AS payment_records,
    COUNT(*) / SUM(COUNT(*)) OVER () AS share_of_records
FROM order_payments op
WHERE op.payment_type = 'credit_card'
  AND op.payment_installments > 0
GROUP BY installment_category;


-- 6.3 Payment value analysis by credit-card instalment category
-- To be completed after defining and validating the required comparison metrics.
-- Analyse payment records, not whole orders.


/*=============================================================================
07. FINAL DATASET VIEWS
=============================================================================*/

-- View definitions will be added here after confirming each view's:
-- 1. Business purpose
-- 2. Grain
-- 3. Required dimensions and measures
-- 4. Data-quality and aggregation rules

-- 7.1 View for answering questions related to payment type
CREATE OR REPLACE VIEW payment_method_performance AS
WITH payment_ranked AS
(
    SELECT
    	op.order_id, 
        op.payment_type,
        op.payment_value,
        ROW_NUMBER() OVER (
            PARTITION BY op.payment_type
            ORDER BY op.payment_value
        ) AS row_num,
        COUNT(*) OVER (
            PARTITION BY op.payment_type
        ) AS total_records
    FROM order_payments op
)
SELECT
    payment_type,
    COUNT(*) as total_records,
    COUNT(DISTINCT order_id) as distinct_orders,
    ROUND(MIN(payment_value), 2) AS min_payment_value,
    ROUND(MAX(payment_value), 2) AS max_payment_value,
    ROUND(AVG(payment_value), 2) AS avg_payment_value,
    ROUND(
        AVG(
            CASE
                WHEN row_num IN (
                    FLOOR((total_records + 1) / 2),
                    CEIL((total_records + 1) / 2)
                )
                THEN payment_value
            END
        ),
        2
    ) AS median_payment_value,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(SUM(payment_value)/SUM(SUM(payment_value)) OVER(),5) as payment_value_share
FROM payment_ranked
GROUP BY payment_type;


-- validating the view

SELECT 
	COUNT(pmp.payment_type ) as no_of_types,
	SUM(pmp.total_records ) as total_records,
	SUM(pmp.total_payment_value ) as total_pay,
	SUM(pmp.payment_value_share ) as sum_share
FROM payment_method_performance pmp ;	



-- 7.2 order payment summary 
CREATE OR REPLACE VIEW order_payment_summary AS
SELECT
	op.order_id ,
	COUNT(*) as total_payment_records,
	COUNT(DISTINCT op.payment_type ) as distinct_payment_methods,
	SUM(op.payment_value ) as total_order_payment_value
FROM order_payments op 
GROUP BY op.order_id ;


-- validating view
SELECT 
	COUNT(*) as total_rows,
	SUM(ops.total_payment_records ) as total_records,
	SUM(ops.total_order_payment_value )
FROM order_payment_summary ops ;



-- 7.3 Creating payment_installment_analysis view 



CREATE OR REPLACE VIEW payment_installment_analysis AS
SELECT
	t1.payment_type,
	t1.payment_installments,
	COUNT(*) as total_records,
	ROUND(SUM(t1.payment_value),2) as total_payment,
	ROUND(AVG(t1.payment_value),2) as avg_payment,
	ROUND(AVG(CASE 
		WHEN row_num IN (FLOOR((total_records + 1) / 2),CEIL((total_records + 1) / 2))
		THEN payment_value END),2) as median_payment
FROM(
SELECT 
	op.payment_type ,
	op.payment_installments,
	op.payment_value,
	ROW_NUMBER() OVER(PARTITION BY op.payment_type ,op.payment_installments ORDER BY op.payment_value ASC) as row_num,
	COUNT(*) OVER(PARTITION BY op.payment_type ,op.payment_installments) as total_records
FROM order_payments op 
-- ORDER BY op.payment_type, op.payment_installments, row_num;
)t1
GROUP BY t1.payment_type,
	t1.payment_installments;




-- 7.4 Creating monthly_payment_trends view 

CREATE OR REPLACE VIEW monthly_payment_trends AS
SELECT
    t.purchase_month,
    t.payment_type,
    COUNT(*) AS total_payment_records,
    ROUND(SUM(t.payment_value), 2) AS total_payment_value,
    ROUND(SUM(t.payment_value) / COUNT(*), 2) AS avg_payment_per_record,
    SUM(t.payment_value)
        / SUM(SUM(t.payment_value)) OVER (
            PARTITION BY t.purchase_month
        ) AS payment_value_share_per_month,
    COUNT(DISTINCT t.order_id) AS unique_orders
FROM
(
    SELECT
        op.order_id,
        op.payment_type,
        op.payment_value,
        CAST(
            DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
            AS DATE
        ) AS purchase_month
    FROM order_payments op
    LEFT JOIN orders o
        ON op.order_id = o.order_id
) t
GROUP BY
    t.purchase_month,
    t.payment_type
ORDER BY
    t.purchase_month,
    t.payment_type;




