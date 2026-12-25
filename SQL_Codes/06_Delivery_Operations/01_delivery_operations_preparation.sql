USE olist;


/*
===============================================================================
OLIST E-COMMERCE PROJECT
DELIVERY & OPERATIONS ANALYTICS
===============================================================================

Purpose
-------
Prepare and validate delivery-level datasets for the Delivery & Operations
Analytics dashboard:
1. Delivery reliability and on-time performance
2. Delivery estimation accuracy
3. Operational efficiency across fulfilment stages
4. Geographical delivery performance
5. Seller-associated delivery performance
6. Monthly delivery performance trends

Existing dependencies
---------------------
The following view is assumed to exist already:
- orders_analysis
The source tables used are:
- orders
- customers
- order_items
- sellers

Grain
-----
Order-level analysis: one row per order_id.
Seller-level analysis: one row per seller_id and order_id.
*/




/*=============================================================================
01. BASIC REVIEW -Orders Analysis View
=============================================================================*/

SELECT 
	*
FROM orders_analysis oa
LIMIT 5;

-- Checking timestamp completeness
SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_purchase_timestamp  IS NULL) AS missing_purchase,
    SUM(order_approved_at IS NULL) AS missing_approval,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM orders_analysis
GROUP BY order_status
ORDER BY total_orders DESC;


-- timestamp sequence integrity.
SELECT
    COUNT(*) AS total_orders,
    SUM(order_approved_at < order_purchase_timestamp) AS approval_before_purchase,
    SUM(order_delivered_carrier_date < order_approved_at) AS carrier_before_approval,
    SUM(order_delivered_customer_date < order_delivered_carrier_date) AS delivery_before_carrier
FROM orders_analysis;

-- checking for carrier before approval 

SELECT
    order_status,
    COUNT(*) AS invalid_carrier_sequence
FROM orders_analysis
WHERE order_delivered_carrier_date < order_approved_at
GROUP BY order_status
ORDER BY invalid_carrier_sequence DESC;



-- 1.1 Reviewing data where the carrier date is before approval date 

-- checking the data where the carrier before approval

SELECT
	AVG(t.date_diff ) as avg_diff,
	MAX(t.date_diff ) as max_diff,
	MIN(t.date_diff ) as min_diff,
	ROUND(AVG(CASE 
                WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2), CEIL((t.total_rows + 1) / 2)) 
                THEN t.date_diff END), 5) AS median_diff
FROM(
SELECT
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	oa.order_delivered_carrier_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_approved_at ,oa.order_delivered_carrier_date  )/86400,5) as date_diff,
	ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND, oa.order_approved_at, oa.order_delivered_carrier_date)) AS row_num,
    COUNT(*) OVER () AS total_rows
FROM orders_analysis oa 
WHERE order_delivered_carrier_date < order_approved_at
)t;



-- Distributing records into 3 buckets

WITH main_df as
(SELECT
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	oa.order_delivered_carrier_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_approved_at ,oa.order_delivered_carrier_date  )/86400,5) as date_diff,
	ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND, oa.order_approved_at, oa.order_delivered_carrier_date)) AS row_num,
    COUNT(*) OVER () AS total_rows
FROM orders_analysis oa 
WHERE order_delivered_carrier_date < order_approved_at
),
req_df as(
SELECT 
	order_status ,
	CASE WHEN date_diff > -1 THEN 'Less_than_1_days'
		WHEN date_diff BETWEEN -7 AND -1 THEN 'Between_1_&_7_days'
		ELSE 'More_Than_7_Dyas'
	END as date_bucket
FROM main_df 
)
SELECT
	date_bucket ,
	COUNT(*) as records,
	SUM(COUNT(*) ) OVER() as total_records,
	ROUND(COUNT(*)/SUM(COUNT(*) ) OVER()  ,2) as per_distribution
FROM req_df 
GROUP BY date_bucket ;





-- 1.2 Reviewing data where the delivery date is before carrier date 

-- checking the data where the delivery before carrier

SELECT
	AVG(t.date_diff ) as avg_diff,
	MAX(t.date_diff ) as max_diff,
	MIN(t.date_diff ) as min_diff,
	ROUND(AVG(CASE 
                WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2), CEIL((t.total_rows + 1) / 2)) 
                THEN t.date_diff END), 5) AS median_diff
FROM(
SELECT
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_delivered_carrier_date ,
	oa.order_delivered_customer_date ,	
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_delivered_carrier_date ,oa.order_delivered_customer_date  )/86400,5) as date_diff,
	ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND, oa.order_delivered_carrier_date, oa.order_delivered_customer_date)) AS row_num,
    COUNT(*) OVER () AS total_rows
FROM orders_analysis oa 
WHERE oa.order_delivered_customer_date  < oa.order_delivered_carrier_date 
)t;



-- Distributing records into 3 buckets

WITH main_df as
(SELECT
	oa.order_status ,
	oa.order_purchase_timestamp ,	
	oa.order_delivered_carrier_date ,
	oa.order_delivered_customer_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_delivered_carrier_date ,oa.order_delivered_customer_date  )/86400,5) as date_diff,
	ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND, oa.order_delivered_carrier_date, oa.order_delivered_customer_date)) AS row_num,
    COUNT(*) OVER () AS total_rows
FROM orders_analysis oa 
WHERE order_delivered_customer_date < order_delivered_carrier_date
),
req_df as(
SELECT 
	order_status ,
	CASE WHEN date_diff > -1 THEN 'Less_than_1_days'
		WHEN date_diff BETWEEN -7 AND -1 THEN 'Between_1_&_7_days'
		ELSE 'More_Than_7_Dyas'
	END as date_bucket
FROM main_df 
)
SELECT
	date_bucket ,
	COUNT(*) as records,
	SUM(COUNT(*) ) OVER() as total_records,
	ROUND(COUNT(*)/SUM(COUNT(*) ) OVER()  ,2) as per_distribution
FROM req_df 
GROUP BY date_bucket ;



-- 1.3 Checking for missing timestamps at every stage in orders analysis 


SELECT 
	COUNT(*) as total_records,
	SUM(oa.order_purchase_timestamp IS NULL) as missing_purchase_ts,
	SUM(oa.order_approved_at IS NULL) as missing_approval_ts,
	SUM(oa.order_delivered_carrier_date IS NULL) as missing_carrier_ts,
	SUM(oa.order_estimated_delivery_date IS NULL) as missing_estimated_ts,
	SUM(oa.order_delivered_customer_date  IS NULL) as missing_delivered_ts
FROM orders_analysis oa ;



/*=============================================================================
02. DELIVERY RELIABILITY - Eligible Delivered Orders
=============================================================================*/


-- 2.1 Selecting orders where orders are delivered , actual delivery & estimate delivery are not null, purchase timestamp is not nul and delivery is after purchase

SELECT 
	oa.order_id ,
	oa.order_status, 
	oa.order_purchase_timestamp ,
	oa.order_delivered_customer_date ,
	oa.order_estimated_delivery_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_delivered_customer_date  )/86400,5) as actual_delivery_days,
	DATEDIFF(oa.order_delivered_customer_date ,oa.order_estimated_delivery_date  ) as delivery_deviation_days,
	CASE WHEN DATE(oa.order_delivered_customer_date) <= DATE(oa.order_estimated_delivery_date) THEN 'On_Time'
		ELSE 'Delayed'
		END as delivery_status
FROM orders_analysis oa 
WHERE oa.order_status ='delivered'
AND oa.order_purchase_timestamp IS NOT NULL
AND oa.order_delivered_customer_date IS NOT NULL
AND oa.order_estimated_delivery_date IS NOT NULL 
AND oa.order_purchase_timestamp <= oa.order_delivered_customer_date ;



-- 2.2 Validating the fetched data

SELECT
	COUNT(*) as total_records,
	SUM(t.delivery_status = 'On_Time' ) as on_time_deliveries,
	SUM(t.delivery_status = 'Delayed' ) as delayed_deliveries,
	SUM(t.delivery_deviation_days < 0) as negative_deviation,
	SUM(t.delivery_deviation_days = 0) as zero_deviation,
	SUM(t.delivery_deviation_days > 0) as positive_deviation
FROM
(SELECT 
	oa.order_id ,
	oa.order_status, 
	oa.order_purchase_timestamp ,
	oa.order_delivered_customer_date ,
	oa.order_estimated_delivery_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_delivered_customer_date  )/86400,5) as actual_delivery_days,
	DATEDIFF(oa.order_delivered_customer_date ,oa.order_estimated_delivery_date  ) as delivery_deviation_days,
	CASE WHEN DATE(oa.order_delivered_customer_date) <= DATE(oa.order_estimated_delivery_date) THEN 'On_Time'
		ELSE 'Delayed'
		END as delivery_status
FROM orders_analysis oa 
WHERE oa.order_status ='delivered'
AND oa.order_purchase_timestamp IS NOT NULL
AND oa.order_delivered_customer_date IS NOT NULL
AND oa.order_estimated_delivery_date IS NOT NULL 
AND oa.order_purchase_timestamp <= oa.order_delivered_customer_date ) t;


-- 2.3 Creating the view delivery_reliability
CREATE OR REPLACE VIEW delivery_reliability AS
SELECT 
	oa.order_id ,
	oa.order_status, 
	oa.order_purchase_timestamp ,
	oa.order_delivered_customer_date ,
	oa.order_estimated_delivery_date ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_delivered_customer_date  )/86400,5) as actual_delivery_days,	
	DATEDIFF(oa.order_delivered_customer_date ,oa.order_estimated_delivery_date  ) as delivery_deviation_days,
	CASE WHEN DATE(oa.order_delivered_customer_date) <= DATE(oa.order_estimated_delivery_date) THEN 'On_Time'
		ELSE 'Delayed'
		END as delivery_status,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_estimated_delivery_date  )/86400,5) as estimated_delivery_days
FROM orders_analysis oa 
WHERE oa.order_status ='delivered'
AND oa.order_purchase_timestamp IS NOT NULL
AND oa.order_delivered_customer_date IS NOT NULL
AND oa.order_estimated_delivery_date IS NOT NULL 
AND oa.order_purchase_timestamp <= oa.order_delivered_customer_date ;



SELECT * 
FROM delivery_reliability dr limit 10;

/*=============================================================================
03. DELIVERY ESTIMATION ACCURACY - Eligible Delivered Orders
=============================================================================*/



-- 3.1 Delivery delay severity among delayed orders

SELECT
    AVG(t.date_diff) AS avg_delay_days,
    MAX(t.date_diff) AS max_delay_days,
    MIN(t.date_diff) AS min_delay_days,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.date_diff
        END), 2) AS median_delay_days
FROM (
    SELECT
        dr.delivery_deviation_days AS date_diff,
        ROW_NUMBER() OVER (ORDER BY dr.delivery_deviation_days ASC) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
    WHERE dr.delivery_status = 'Delayed'
) t;



-- Distributing records into 3 buckets


WITH select_df AS
(SELECT
	dr.order_id ,
	CASE WHEN dr.delivery_deviation_days  < 10 THEN 'Less_than_10_days'
		WHEN dr.delivery_deviation_days  BETWEEN 10 AND 30 THEN 'Between_10_&_30_days'
		ELSE 'More_Than_30_days'
	END as delay_date_bucket
FROM delivery_reliability dr
WHERE dr.delivery_status  ='Delayed')
SELECT
	delay_date_bucket ,	
	COUNT(*) as bucket_delay_orders
FROM select_df 
GROUP BY delay_date_bucket ;


-- Checking orders where deviation is greater than 30 Days


SELECT 
	*
FROM delivery_reliability dr
WHERE dr.delivery_status ='Delayed' AND dr.delivery_deviation_days >30;





-- 3.2 Delivery earliness check among on time orders


SELECT
    AVG(t.date_diff) AS avg_early_days,
    MAX(t.date_diff) AS max_early_days,
    MIN(t.date_diff) AS min_early_days,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.date_diff
        END), 2) AS median_early_days
FROM (
    SELECT
        dr.delivery_deviation_days AS date_diff,
        ROW_NUMBER() OVER (ORDER BY dr.delivery_deviation_days ASC) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
    WHERE DATE(dr.order_delivered_customer_date ) < DATE(dr.order_estimated_delivery_date )
) t;







-- 3.3 Calculating Overall Avergae and Median Delivery Deviation


SELECT
    AVG(t.date_diff) AS avg_deviation,
    MAX(t.date_diff) AS max_deviation,
    MIN(t.date_diff) AS min_deviation,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.date_diff
        END), 2) AS median_deviation
FROM (
    SELECT
        dr.delivery_deviation_days AS date_diff,
        ROW_NUMBER() OVER (ORDER BY dr.delivery_deviation_days ASC) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
) t;



-- 3.4 Calculating Absolute Overall Avergae and Median Delivery Deviation


SELECT
    AVG(ABS(t.date_diff)) AS avg_deviation,
    MAX(ABS(t.date_diff)) AS max_deviation,
    MIN(ABS(t.date_diff)) AS min_deviation,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN ABS(t.date_diff)
        END), 2) AS median_deviation
FROM (
    SELECT
        dr.delivery_deviation_days AS date_diff,
        ROW_NUMBER() OVER (ORDER BY ABS(dr.delivery_deviation_days) ASC) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
) t;






-- 3.5 Calculating Average Estimated Delivery Duration
SELECT
    AVG(t.estimated_delivery_days ) AS avg_estimate,
    MAX(t.estimated_delivery_days ) AS max_estimate,
    MIN(t.estimated_delivery_days ) AS min_estimate,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.estimated_delivery_days 
        END), 2) AS median_estimate
FROM (
    SELECT
        ROUND(TIMESTAMPDIFF(SECOND,dr.order_purchase_timestamp ,dr.order_estimated_delivery_date  )/86400,5) as estimated_delivery_days,
        ROW_NUMBER() OVER (ORDER BY ROUND(TIMESTAMPDIFF(SECOND,dr.order_purchase_timestamp ,dr.order_estimated_delivery_date  )/86400,5) ASC) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
) t;



-- 3.6 Calculating Median Estimated Delivery Duration Aonside Median Actual Delivery Duration
SELECT   
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.estimated_delivery_days 
        END), 2) AS median_estimate,
    ROUND(AVG(CASE WHEN t.row_num2 IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.actual_delivery_days 
        END), 2) AS median_actual
FROM (
    SELECT
    	dr.actual_delivery_days,
        ROUND(TIMESTAMPDIFF(SECOND,dr.order_purchase_timestamp ,dr.order_estimated_delivery_date  )/86400,5) as estimated_delivery_days,
        ROW_NUMBER() OVER (ORDER BY ROUND(TIMESTAMPDIFF(SECOND,dr.order_purchase_timestamp ,dr.order_estimated_delivery_date  )/86400,5) ASC) AS row_num,
        ROW_NUMBER() OVER (ORDER BY dr.actual_delivery_days ASC) AS row_num2,
        COUNT(*) OVER () AS total_rows
    FROM delivery_reliability dr
) t;





/*=============================================================================
04. OPERATIONAL EFFICIENCY
=============================================================================*/



-- 4.1 Gathering data from orders analyis for evaluating purchase to approval stage

SELECT 
	oa.order_id ,
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_approved_at  )/86400,5) as time_to_approval	
FROM orders_analysis oa
WHERE oa.order_purchase_timestamp IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_purchase_timestamp <= oa.order_approved_at ;



-- checking variation in time to approval


SELECT
    AVG(t.time_to_approval ) AS avg_time_to_approve,
    MAX(t.time_to_approval ) AS max_time_to_approve,
    MIN(t.time_to_approval ) AS min_time_to_approve,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.time_to_approval 
        END), 2) AS median_time_to_approve
FROM(
SELECT 
	oa.order_id ,
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_approved_at  )/86400,5) as time_to_approval,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_approved_at  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_purchase_timestamp IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_purchase_timestamp <= oa.order_approved_at 
)t;


-- Investigating the Top 10 orders which took the longest apporval time


SELECT 
	oa.order_id ,
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_approved_at  )/86400,5) as time_to_approval	
FROM orders_analysis oa
WHERE oa.order_purchase_timestamp IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_purchase_timestamp <= oa.order_approved_at
ORDER BY time_to_approval  DESC LIMIT 10;	



-- Distributing records into 3 buckets
WITH ref_df AS
(SELECT 
	oa.order_id ,
	oa.order_status ,
	oa.order_purchase_timestamp ,
	oa.order_approved_at ,
	ROUND(TIMESTAMPDIFF(SECOND,oa.order_purchase_timestamp ,oa.order_approved_at  )/86400,5) as time_to_approval	
FROM orders_analysis oa
WHERE oa.order_purchase_timestamp IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_purchase_timestamp <= oa.order_approved_at
),
ref_df2 AS(
SELECT
	order_id,
	time_to_approval,
	CASE WHEN time_to_approval <= 1 THEN 'Less_or_Equal_to_1'
		WHEN time_to_approval > 1 AND time_to_approval <= 7 THEN 'More_Than_1_Upto_7'
		ELSE 'Greater_than_7_Days'
		END as days_bucket
FROM ref_df 
)
SELECT 
	days_bucket ,
	COUNT(*) as records,
	COUNT(*)/SUM(COUNT(*)) OVER() as per_contribution
FROM ref_df2 
GROUP BY days_bucket ;





-- 4.2 Gathering data from orders analyis for evaluating approval to carrier stage

SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_approved_at ,
	oa.order_delivered_carrier_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_approved_at,oa.order_delivered_carrier_date)/86400,5) as time_to_carrier
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_approved_at  <= oa.order_delivered_carrier_date ;



-- checking variation in time to approval


SELECT
    AVG(t.time_to_carrier ) AS avg_time_to_carrier,
    MAX(t.time_to_carrier ) AS max_time_to_carrier,
    MIN(t.time_to_carrier ) AS min_time_to_carrier,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.time_to_carrier 
        END), 2) AS median_time_to_carrier
FROM(
SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_approved_at ,
	oa.order_delivered_carrier_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_approved_at,oa.order_delivered_carrier_date)/86400,5) as time_to_carrier,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_approved_at,oa.order_delivered_carrier_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_approved_at  <= oa.order_delivered_carrier_date
)t;


-- Investigating the Top 10 orders which took the longest carrier time


SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_approved_at ,
	oa.order_delivered_carrier_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_approved_at,oa.order_delivered_carrier_date)/86400,5) as time_to_carrier,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_approved_at,oa.order_delivered_carrier_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_approved_at  <= oa.order_delivered_carrier_date
ORDER BY time_to_carrier  DESC LIMIT 20;	



-- Distributing records into 3 buckets
WITH ref_df AS
(SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_approved_at ,
	oa.order_delivered_carrier_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_approved_at,oa.order_delivered_carrier_date)/86400,5) as time_to_carrier,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_approved_at,oa.order_delivered_carrier_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_approved_at IS NOT NULL
AND oa.order_approved_at  <= oa.order_delivered_carrier_date
),
ref_df2 AS(
SELECT
	order_id,
	time_to_carrier,
	CASE WHEN time_to_carrier <= 1 THEN 'Less_or_Equal_to_1'
		WHEN time_to_carrier > 1 AND time_to_carrier <= 7 THEN 'More_Than_1_Upto_7'
		ELSE 'Greater_than_7_Days'
		END as days_carrier_bucket
FROM ref_df 
)
SELECT 
	days_carrier_bucket ,
	COUNT(*) as records,
	COUNT(*)/SUM(COUNT(*)) OVER() as per_contribution
FROM ref_df2 
GROUP BY days_carrier_bucket ;





-- 4.3 Gathering data from orders analyis for evaluating carrier to delivery stage

SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_delivered_carrier_date  ,
	oa.order_delivered_customer_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_delivered_carrier_date,oa.order_delivered_customer_date )/86400,5) as time_to_deliver
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_delivered_customer_date  IS NOT NULL
AND oa.order_delivered_carrier_date   <= oa.order_delivered_customer_date ;



-- checking variation in time to deliver


SELECT
    AVG(t.time_to_deliver ) AS avg_time_to_deliver,
    MAX(t.time_to_deliver ) AS max_time_to_deliver,
    MIN(t.time_to_deliver ) AS min_time_to_deiver,
    ROUND(AVG(CASE WHEN t.row_num IN (FLOOR((t.total_rows + 1) / 2),CEIL((t.total_rows + 1) / 2))
    	THEN t.time_to_deliver 
        END), 2) AS median_time_to_deliver
FROM(
SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_delivered_carrier_date  ,
	oa.order_delivered_customer_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_delivered_carrier_date,oa.order_delivered_customer_date )/86400,5) as time_to_deliver,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_delivered_carrier_date,oa.order_delivered_customer_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_delivered_customer_date  IS NOT NULL
AND oa.order_delivered_carrier_date   <= oa.order_delivered_customer_date 
)t;


-- Investigating the Top 10 orders which took the longest deliver time


SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_delivered_carrier_date  ,
	oa.order_delivered_customer_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_delivered_carrier_date,oa.order_delivered_customer_date )/86400,5) as time_to_deliver,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_delivered_carrier_date,oa.order_delivered_customer_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_delivered_customer_date  IS NOT NULL
AND oa.order_delivered_carrier_date   <= oa.order_delivered_customer_date 
ORDER BY time_to_deliver  DESC LIMIT 20;	



-- Distributing records into 3 buckets
WITH ref_df AS
(SELECT 
	oa.order_id ,
	oa.order_status ,	
	oa.order_delivered_carrier_date  ,
	oa.order_delivered_customer_date  ,
	ROUND(TIMESTAMPDIFF(SECOND ,oa.order_delivered_carrier_date,oa.order_delivered_customer_date )/86400,5) as time_to_deliver,
	ROW_NUMBER() OVER(ORDER BY ROUND(TIMESTAMPDIFF(SECOND,oa.order_delivered_carrier_date,oa.order_delivered_customer_date  )/86400,5) ASC) as row_num,
	COUNT(*) OVER() as total_rows
FROM orders_analysis oa
WHERE oa.order_delivered_carrier_date  IS NOT NULL
AND oa.order_delivered_customer_date  IS NOT NULL
AND oa.order_delivered_carrier_date   <= oa.order_delivered_customer_date 
),
ref_df2 AS(
SELECT
	order_id,
	time_to_deliver,
	CASE WHEN time_to_deliver <= 1 THEN 'Less_or_Equal_to_1'
		WHEN time_to_deliver > 1 AND time_to_deliver <= 7 THEN 'More_Than_1_Upto_7'
		ELSE 'Greater_than_7_Days'
		END as days_deliver_bucket
FROM ref_df 
)
SELECT 
	days_deliver_bucket ,
	COUNT(*) as records,
	COUNT(*)/SUM(COUNT(*)) OVER() as per_contribution
FROM ref_df2 
GROUP BY days_deliver_bucket ;


-- 4.4 Creating consolidated operational efficiency view

CREATE OR REPLACE VIEW operational_efficiency_metrics AS
SELECT
    'Purchase to Approval' AS fulfillment_stage,
    COUNT(*) AS eligible_orders,
    ROUND(AVG(time_to_approval), 3) AS avg_duration_days,
    ROUND(AVG(CASE
        WHEN row_num IN (FLOOR((total_rows + 1) / 2),
                         CEIL((total_rows + 1) / 2))
        THEN time_to_approval
    END), 2) AS median_duration_days,
    MIN(time_to_approval) AS min_duration_days,
    MAX(time_to_approval) AS max_duration_days
FROM (
    SELECT
        ROUND(TIMESTAMPDIFF(SECOND,
            order_purchase_timestamp,
            order_approved_at) / 86400, 5) AS time_to_approval,
        ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND,
            order_purchase_timestamp,
            order_approved_at)) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM orders_analysis
    WHERE order_purchase_timestamp IS NOT NULL
      AND order_approved_at IS NOT NULL
      AND order_purchase_timestamp <= order_approved_at
) t1
UNION ALL
SELECT
    'Approval to Carrier',
    COUNT(*),
    ROUND(AVG(time_to_carrier), 3),
    ROUND(AVG(CASE WHEN row_num IN (FLOOR((total_rows + 1) / 2), CEIL((total_rows + 1) / 2)) THEN time_to_carrier END), 2),
    MIN(time_to_carrier),
    MAX(time_to_carrier)
FROM (
    SELECT
        ROUND(TIMESTAMPDIFF(SECOND,
            order_approved_at,
            order_delivered_carrier_date) / 86400, 5) AS time_to_carrier,
        ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND,
            order_approved_at,
            order_delivered_carrier_date)) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM orders_analysis
    WHERE order_delivered_carrier_date IS NOT NULL
      AND order_approved_at IS NOT NULL
      AND order_approved_at <= order_delivered_carrier_date
) t2
UNION ALL
SELECT
    'Carrier to Customer',
    COUNT(*),
    ROUND(AVG(time_to_deliver), 3),
    ROUND(AVG(CASE
        WHEN row_num IN (FLOOR((total_rows + 1) / 2),
                         CEIL((total_rows + 1) / 2))
        THEN time_to_deliver
    END), 2),
    MIN(time_to_deliver),
    MAX(time_to_deliver)
FROM (
    SELECT
        ROUND(TIMESTAMPDIFF(SECOND,
            order_delivered_carrier_date,
            order_delivered_customer_date) / 86400, 5) AS time_to_deliver,
        ROW_NUMBER() OVER (ORDER BY TIMESTAMPDIFF(SECOND,
            order_delivered_carrier_date,
            order_delivered_customer_date)) AS row_num,
        COUNT(*) OVER () AS total_rows
    FROM orders_analysis
    WHERE order_delivered_carrier_date IS NOT NULL
      AND order_delivered_customer_date IS NOT NULL
      AND order_delivered_carrier_date <= order_delivered_customer_date
) t3;


-- validating the view 
SELECT *
FROM operational_efficiency_metrics;




/*=============================================================================
05. GEOGRAPHICAL PERFORMANCE
=============================================================================*/



-- 5.1 Matching Delivery reliability with orders analysis to find matching orders

SELECT
	dr.order_id ,
	dr.order_status ,
	dr.order_purchase_timestamp ,
	dr.order_delivered_customer_date ,
	dr.order_estimated_delivery_date,
	dr.actual_delivery_days ,
	dr.delivery_deviation_days ,
	dr.delivery_status ,
	oa.customer_city ,
	oa.customer_state 
FROM delivery_reliability dr 
LEFT JOIN orders_analysis oa 
ON dr.order_id = oa.order_id; 



-- 5.2 Checking how many locations are missing 


SELECT
	COUNT(*) as total_entries_dr,
	SUM(tt.customer_state  IS NULL) as missing_state,
	COUNT(DISTINCT tt.customer_state ) as unqiue_states
FROM(
SELECT
	dr.order_id ,
	dr.order_status ,
	dr.order_purchase_timestamp ,
	dr.order_delivered_customer_date ,
	dr.order_estimated_delivery_date,
	dr.actual_delivery_days ,
	dr.delivery_deviation_days ,
	dr.delivery_status ,
	oa.customer_city ,
	oa.customer_state 
FROM delivery_reliability dr 
LEFT JOIN orders_analysis oa 
ON dr.order_id = oa.order_id 
)tt;



-- 5.3 aggregating delivery reliability state wise 
-- creating view for State wise data
CREATE OR REPLACE VIEW state_delivery_performance AS
SELECT
	t1.customer_state ,
	COUNT(*) as total_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END) as on_time_orders,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END) as delayed_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END)/COUNT(*) as on_time_delivery_rate,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END)/COUNT(*) as delayed_delivery_rate,
	AVG(t1.actual_delivery_days ) as avg_actual_delivery_days
FROM(
SELECT
	dr.order_id ,
	dr.order_status ,
	dr.order_purchase_timestamp ,
	dr.order_delivered_customer_date ,
	dr.order_estimated_delivery_date,
	dr.actual_delivery_days ,
	dr.delivery_deviation_days ,
	dr.delivery_status ,
	oa.customer_city ,
	oa.customer_state 
FROM delivery_reliability dr 
LEFT JOIN orders_analysis oa 
ON dr.order_id = oa.order_id 
)t1
GROUP BY t1.customer_state ;


-- validating the view

SELECT
    COUNT(*) AS total_states,
    SUM(total_orders) AS total_orders,
    SUM(on_time_orders) AS on_time_orders,
    SUM(delayed_orders) AS delayed_orders
FROM state_delivery_performance;



-- 	Calculating order statistics for state level aggregation



WITH state_performance AS (
    SELECT
        oa.customer_state,
        COUNT(*) AS total_orders
    FROM delivery_reliability dr
    LEFT JOIN orders_analysis oa
        ON dr.order_id = oa.order_id
    GROUP BY oa.customer_state
),
ranked_states AS (
    SELECT
        customer_state,
        total_orders,
        ROW_NUMBER() OVER (ORDER BY total_orders ASC) AS row_num,
        COUNT(*) OVER () AS total_states
    FROM state_performance
)
SELECT
    ROUND(AVG(total_orders), 2) AS avg_orders_per_state,
    ROUND(AVG(
        CASE
            WHEN row_num IN (
                FLOOR((total_states + 1) / 2),
                CEIL((total_states + 1) / 2)
            )
            THEN total_orders
        END
    ), 2) AS median_orders_per_state,
    MIN(total_orders) AS min_orders,
    MAX(total_orders) AS max_orders
FROM ranked_states;


-- adding order volume filter to state level data 

-- greater than median of state level orders
SELECT
	t1.customer_state ,
	COUNT(*) as total_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END) as on_time_orders,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END) as delayed_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END)/COUNT(*) as on_time_delivery_rate,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END)/COUNT(*) as delayed_delivery_rate,
	AVG(t1.actual_delivery_days ) as avg_actual_delivery_days
FROM(
SELECT
	dr.order_id ,
	dr.order_status ,
	dr.order_purchase_timestamp ,
	dr.order_delivered_customer_date ,
	dr.order_estimated_delivery_date,
	dr.actual_delivery_days ,
	dr.delivery_deviation_days ,
	dr.delivery_status ,
	oa.customer_city ,
	oa.customer_state 
FROM delivery_reliability dr 
LEFT JOIN orders_analysis oa 
ON dr.order_id = oa.order_id 
)t1
GROUP BY t1.customer_state 
HAVING total_orders >= 886;

-- lesser than median of state level orders
SELECT
	t1.customer_state ,
	COUNT(*) as total_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END) as on_time_orders,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END) as delayed_orders,
	SUM(CASE WHEN t1.delivery_status ='On_Time' THEN 1 ELSE 0 END)/COUNT(*) as on_time_delivery_rate,
	SUM(CASE WHEN t1.delivery_status ='Delayed' THEN 1 ELSE 0 END)/COUNT(*) as delayed_delivery_rate,
	AVG(t1.actual_delivery_days ) as avg_actual_delivery_days
FROM(
SELECT
	dr.order_id ,
	dr.order_status ,
	dr.order_purchase_timestamp ,
	dr.order_delivered_customer_date ,
	dr.order_estimated_delivery_date,
	dr.actual_delivery_days ,
	dr.delivery_deviation_days ,
	dr.delivery_status ,
	oa.customer_city ,
	oa.customer_state 
FROM delivery_reliability dr 
LEFT JOIN orders_analysis oa 
ON dr.order_id = oa.order_id 
)t1
GROUP BY t1.customer_state 
HAVING total_orders < 886;




WITH state_performance AS (
    SELECT
        oa.customer_state,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN dr.delivery_status = 'Delayed'
                 THEN 1 ELSE 0 END) AS delayed_orders,
        AVG(dr.actual_delivery_days) AS avg_actual_delivery_days
    FROM delivery_reliability dr
    LEFT JOIN orders_analysis oa
        ON dr.order_id = oa.order_id
    GROUP BY oa.customer_state),
volume_groups AS (
    SELECT
        *,
        CASE
            WHEN total_orders >= 886 THEN 'Higher_Volume'
            ELSE 'Lower_Volume'
        END AS volume_category
    FROM state_performance
)
SELECT
    volume_category,
    SUM(total_orders) AS total_delivered_orders,
    SUM(delayed_orders) AS total_delayed_orders,
    ROUND(
        SUM(delayed_orders) / SUM(total_orders),
        4
    ) AS delay_rate,
    ROUND(
        SUM(total_orders * avg_actual_delivery_days)
        / SUM(total_orders),
        2
    ) AS avg_actual_delivery_days
FROM volume_groups
GROUP BY volume_category;





/*=============================================================================
06. SELLER	 PERFORMANCE
=============================================================================*/



-- 6.1 Checking multiple sellers per order

WITH order_seller_count AS (
    SELECT
        order_id,
        COUNT(DISTINCT seller_id) AS seller_count
    FROM order_items
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_delivered_orders,
    SUM(CASE
        WHEN osc.seller_count = 1 THEN 1
        ELSE 0
    END) AS single_seller_orders,
    SUM(CASE
        WHEN osc.seller_count > 1 THEN 1
        ELSE 0
    END) AS multiple_seller_orders,
    SUM(CASE
        WHEN osc.seller_count IS NULL THEN 1
        ELSE 0
    END) AS orders_without_seller_match
FROM delivery_reliability dr
LEFT JOIN order_seller_count osc
    ON dr.order_id = osc.order_id;




-- 6.2 Seller-level delivery performance

CREATE OR REPLACE VIEW seller_delivery_performance AS
WITH order_seller AS
(    SELECT DISTINCT
        dr.order_id,
        oi.seller_id,
        dr.delivery_status,
        dr.actual_delivery_days
    FROM delivery_reliability dr
    INNER JOIN order_items oi
        ON dr.order_id = oi.order_id
)
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(CASE
        WHEN delivery_status = 'On_Time' THEN 1
        ELSE 0
    END) AS on_time_orders,
    SUM(CASE
        WHEN delivery_status = 'Delayed' THEN 1
        ELSE 0
    END) AS delayed_orders,
    ROUND(SUM(CASE WHEN delivery_status = 'On_Time' THEN 1 ELSE 0 END)/ COUNT(DISTINCT order_id), 4) AS on_time_delivery_rate,
    ROUND(AVG(actual_delivery_days), 2) AS avg_actual_delivery_days
FROM order_seller
GROUP BY seller_id;


-- validating the created view 
SELECT
    COUNT(*) AS total_sellers,
    SUM(total_orders) AS total_orders,
    SUM(on_time_orders) AS on_time_orders,
    SUM(delayed_orders) AS delayed_orders
FROM seller_delivery_performance;



SELECT 
	COUNT(DISTINCT oi.seller_id )
FROM order_items oi ;



-- 6.3 Analysing Seller Order Volume Distribution

WITH order_seller AS(
    SELECT DISTINCT
        dr.order_id,
        oi.seller_id,
        dr.delivery_status,
        dr.actual_delivery_days
    FROM delivery_reliability dr
    INNER JOIN order_items oi
        ON dr.order_id = oi.order_id
),
seller_performance AS(
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM order_seller
    GROUP BY seller_id
)
SELECT
    MIN(total_orders) AS min_orders,
    ROUND(AVG(total_orders), 2) AS avg_orders,
    MAX(total_orders) AS max_orders,
    (
        SELECT AVG(total_orders)
        FROM
        (
            SELECT
                total_orders,
                ROW_NUMBER() OVER (ORDER BY total_orders) AS rn,
                COUNT(*) OVER () AS total_sellers
            FROM seller_performance
        ) ranked_sellers
        WHERE rn IN (
            FLOOR((total_sellers + 1) / 2),
            FLOOR((total_sellers + 2) / 2)
        )
    ) AS median_orders
FROM seller_performance;



-- 6.4 Comparing Delivery Performance by Seller Volume

WITH order_seller AS
(    SELECT DISTINCT
        dr.order_id,
        oi.seller_id,
        dr.delivery_status,
        dr.actual_delivery_days
    FROM delivery_reliability dr
    INNER JOIN order_items oi
        ON dr.order_id = oi.order_id
),
seller_performance AS
(
    SELECT
        seller_id,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(CASE WHEN delivery_status = 'Delayed' THEN 1 ELSE 0 END) AS delayed_orders,
        ROUND(AVG(actual_delivery_days), 2) AS avg_delivery_days
    FROM order_seller
    GROUP BY seller_id
),
seller_segments AS
(    SELECT
        *,
        CASE
            WHEN total_orders <= 7 THEN 'Lower_Volume'
            ELSE 'Higher_Volume'
        END AS seller_group
    FROM seller_performance
)
SELECT
    seller_group,
    SUM(total_orders) AS total_orders,
    SUM(delayed_orders) AS delayed_orders,
    ROUND(
        SUM(delayed_orders) / SUM(total_orders), 4
    ) AS delay_rate,
    ROUND(
        SUM(avg_delivery_days * total_orders) / SUM(total_orders), 2
    ) AS avg_delivery_days
FROM seller_segments
GROUP BY seller_group;



/*=============================================================================
07. Monthly Delivery Trends 
=============================================================================*/


SELECT
	CAST(DATE_FORMAT(dr.order_purchase_timestamp,'%Y-%m-01') AS DATE) AS purchase_month,
	COUNT(*) as total_orders,
	SUM(CASE WHEN dr.delivery_status = 'On_Time' THEN 1 ELSE 0 END) AS on_time_orders,
    SUM(CASE WHEN dr.delivery_status = 'Delayed' THEN 1 ELSE 0 END) AS delayed_orders,
	SUM(CASE WHEN dr.delivery_status = 'Delayed' THEN 1 ELSE 0 END)/(COUNT(*)) as delay_rate,
	AVG(dr.actual_delivery_days ) AS avg_actual_delivery_duration
FROM delivery_reliability dr 
GROUP BY purchase_month
ORDER BY purchase_month ASC;



CREATE OR REPLACE VIEW monthly_delivery_metrics AS
SELECT
	CAST(DATE_FORMAT(dr.order_purchase_timestamp,'%Y-%m-01') AS DATE) AS purchase_month,
    COUNT(*) AS eligible_delivered_orders,
    SUM(dr.actual_delivery_days) AS total_delivery_days,
    ROUND(AVG(dr.actual_delivery_days),2) AS average_delivery_days,
    SUM(CASE
            WHEN dr.delivery_status = 'On_Time' THEN 1
            ELSE 0
        END) AS on_time_delivery_records,
    SUM(CASE
            WHEN dr.delivery_status = 'Delayed' THEN 1
            ELSE 0
        END) AS late_delivery_records,
    ROUND(
        SUM(CASE
                WHEN dr.delivery_status = 'On_Time' THEN 1
                ELSE 0
            END) / COUNT(*) , 4
    ) AS on_time_delivery_rate,
    ROUND(
        SUM(CASE
                WHEN dr.delivery_status = 'Delayed' THEN 1
                ELSE 0
            END) / COUNT(*) , 4
    ) AS delayed_delivery_rate
FROM delivery_reliability dr
GROUP BY purchase_month
ORDER BY purchase_month;



SELECT
    SUM(eligible_delivered_orders) AS total_orders,
    SUM(on_time_delivery_records) AS on_time_orders,
    SUM(late_delivery_records) AS delayed_orders
FROM monthly_delivery_metrics;



