

USE olist;

-- =====================================================
-- SALES & REVENUE ANALYSIS
-- Purpose: Create an order-item level analytical dataset
-- Grain: One row per order item
-- Used for: Sales trends, category performance,
--           product performance, order value analysis,
--           and geographical performance.
-- =====================================================




-- =====================================================
-- 01. Combining Order items with orders
-- =====================================================

-- WITH req_df as (
CREATE OR REPLACE VIEW sales_analysis AS
SELECT 	
	oi.order_id,
	oi.order_item_id,
	oi.product_id,
	oi.seller_id,
	oi.price,
	oi.freight_value,
	o.order_status,
	o.order_purchase_timestamp,
	CAST(DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS DATE) AS purchase_month,
	o.customer_id,
	c.customer_unique_id,
-- 	p.product_category_name ,	
-- 	cnt.product_category_name_english ,
	COALESCE(cnt.product_category_name_english,p.product_category_name) AS product_category,
	c.customer_city ,
	c.customer_state ,
	s.seller_city ,
	s.seller_state 
FROM order_items oi
LEFT JOIN orders o
ON oi.order_id = o.order_id
LEFT JOIN products p
ON oi.product_id  = p.product_id
LEFT JOIN category_name_translation cnt 
ON p.product_category_name = cnt.product_category_name 
LEFT JOIN customers c 
on o.customer_id  = c.customer_id  
LEFT JOIN sellers s 
ON oi.seller_id  = s.seller_id;
-- )
-- Validating the data
-- SELECT
-- 	COUNT(*) as total_records,
-- 	COUNT(DISTINCT req_df.order_id,req_df.order_item_id) as unqiue_order_items_comb,
-- 	ROUND(SUM(req_df.price ),2) as GMV,
-- 	SUM(req_df.customer_id IS NULL) as null_customer_id,
-- 	SUM(req_df.customer_unique_id  IS NULL) as null_customer_id,
-- 	SUM(req_df.product_id IS NULL) as null_product_id,
-- 	SUM(req_df.product_category IS NULL ) as null_cat_name,
-- -- 	SUM(req_df.product_category_name_english  IS NULL ) as null_cat_name_translation,
-- 	SUM(req_df.customer_city  IS NULL ) as null_customer_city,
-- 	SUM(req_df.customer_state  IS NULL ) as null_customer_state,
-- 	SUM(req_df.seller_city   IS NULL ) as null_seller_city,
-- 	SUM(req_df.seller_state   IS NULL ) as null_seller_state
-- FROM req_df;

-- TO find which categories do not have a translation
-- SELECT
--     product_category_name,
--     COUNT(*) AS missing_translation_records
-- FROM req_df
-- WHERE product_category_name IS NOT NULL
-- AND product_category_name_english IS NULL
-- GROUP BY product_category_name;