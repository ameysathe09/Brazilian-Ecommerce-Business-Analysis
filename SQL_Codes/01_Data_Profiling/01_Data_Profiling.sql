
-- ============================================================
-- OLIST E-COMMERCE PROJECT
-- DATA PROFILING AND DATA QUALITY VALIDATION
-- Database: olist
-- ============================================================


-- ============================================================
-- 01. DATABASE SELECTION AND TABLE STRUCTURE
-- Purpose: Select the database and inspect table schemas.
-- ============================================================

USE olist;

DESCRIBE customers;
DESCRIBE orders;
DESCRIBE order_items;


-- ============================================================
-- 02. INITIAL DATA OVERVIEW
-- Purpose: Verify row counts after importing CSVs into MySQL.
-- ============================================================

SELECT 'customers' AS table_name, COUNT(*) AS total_rows FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_name_translation', COUNT(*) FROM category_name_translation;


-- ============================================================
-- 03. DATA PROFILING: ORDERS
-- Purpose: Validate order records, missing values and
-- order lifecycle date consistency.
-- ============================================================


-- 3.1 Order status distribution

SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage_of_total
FROM orders
GROUP BY order_status
ORDER BY order_count DESC;


-- 3.2 Missing-value checks

SELECT
    COUNT(*) AS total_orders,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_order_status,
    SUM(order_purchase_timestamp IS NULL) AS missing_purchase_date,
    SUM(order_approved_at IS NULL) AS missing_approval_date,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date,
    SUM(order_estimated_delivery_date IS NULL) AS missing_estimated_date
FROM orders;


-- 3.3 Missing lifecycle dates by order status

SELECT
    order_status,
    COUNT(*) AS total_orders,
    SUM(order_approved_at IS NULL) AS missing_approval,
    SUM(order_delivered_carrier_date IS NULL) AS missing_carrier_date,
    SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- 3.4 Invalid date sequence checks

SELECT
    SUM(order_approved_at < order_purchase_timestamp)
        AS approval_before_purchase,
    SUM(order_delivered_carrier_date < order_approved_at)
        AS carrier_before_approval,
    SUM(order_delivered_customer_date < order_delivered_carrier_date)
        AS delivery_before_carrier
FROM orders;


-- ============================================================
-- 04. DATA PROFILING: ORDER_ITEMS
-- Purpose: Validate item-level records, numerical values,
-- item numbering and relationships with other tables.
-- ============================================================


-- 4.1 Composite key uniqueness
-- Expected unique combination: order_id + order_item_id

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, order_item_id)
        AS unique_order_item_combinations,
    COUNT(*) - COUNT(DISTINCT order_id, order_item_id)
        AS duplicate_combinations
FROM order_items;


-- 4.2 Missing-value checks

SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) AS missing_order_id,
    SUM(order_item_id IS NULL) AS missing_item_id,
    SUM(product_id IS NULL) AS missing_product_id,
    SUM(seller_id IS NULL) AS missing_seller_id,
    SUM(shipping_limit_date IS NULL) AS missing_shipping_date,
    SUM(price IS NULL) AS missing_price,
    SUM(freight_value IS NULL) AS missing_freight
FROM order_items;


-- 4.3 Numerical value validation

SELECT
    SUM(price < 0) AS negative_prices,
    SUM(price = 0) AS zero_prices,
    SUM(freight_value < 0) AS negative_freight,
    SUM(freight_value = 0) AS zero_freight,
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price,
    MIN(freight_value) AS minimum_freight,
    MAX(freight_value) AS maximum_freight
FROM order_items;		


-- 4.4 Item numbering sequence validation
-- Checks whether item numbering starts at 1 and has no gaps.

SELECT
    order_id,
    COUNT(*) AS item_count,
    MIN(order_item_id) AS first_item,
    MAX(order_item_id) AS last_item
FROM order_items
GROUP BY order_id
HAVING MIN(order_item_id) <> 1
    OR MAX(order_item_id) <> COUNT(*);


-- 4.5 Referential integrity
-- Checks whether referenced orders, products and sellers exist.

SELECT
    SUM(o.order_id IS NULL) AS orphan_order_ids,
    SUM(p.product_id IS NULL) AS orphan_product_ids,
    SUM(s.seller_id IS NULL) AS orphan_seller_ids
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id;


-- ============================================================
-- 05. DATA PROFILING: ORDER_PAYMENTS
-- Purpose: Validate payment records, payment methods,
-- installment values, order-level payment totals and
-- relationships with other tables.
-- ============================================================

-- 5.1 Composite key uniqueness
-- Expected unique combination: order_id + payment_sequential

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id, payment_sequential)
        AS unique_order_item_combinations,
    COUNT(*) - COUNT(DISTINCT order_id, payment_sequential)
        AS duplicate_combinations
FROM order_payments;



-- 5.2 Missing-value checks

SELECT
    COUNT(*) AS total_rows,
    SUM(order_id IS NULL) as null_id,
    SUM(payment_sequential IS NULL) as null_pay_seq,
    SUM(payment_type IS NULL) as null_ptype,
    SUM(payment_installments IS NULL) as null_pinst,
    SUM(payment_value IS NULL) as null_pvalues    
FROM order_payments;



-- 5.3 Distribution of data according to payment types


SELECT
	payment_type,
	COUNT(*) as records,
	ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage_of_total
FROM order_payments
GROUP BY payment_type
ORDER BY records ASC;

SELECT *
FROM order_payments
WHERE payment_type = 'not_defined' or payment_type IS NULL or payment_type = '';


-- 5.4  Numerical value validation of payment_value

SELECT
	COUNT(*) AS total_records,
    SUM(payment_value < 0) AS negative_payments,
    SUM(payment_value = 0) AS zero_payments,    
    MIN(payment_value) AS minimum_pay,
    MAX(payment_value) AS maximum_pay,
    AVG(payment_value) AS avg_pay
FROM order_payments;



-- 5.5  Numerical value validation of payment_installments

SELECT
	COUNT(*) AS total_records,	
    SUM(payment_installments < 0) AS negative_installments,
    SUM(payment_installments = 0) AS zero_installments,    
    MIN(payment_installments) AS minimum_installm,
    MAX(payment_installments) AS maximum_installm    
FROM order_payments;


SELECT * 
FROM order_payments
WHERE payment_installments = 0;



-- 5.5.1  Numerical value validation of payment_installments where payment installations are not zero

SELECT
	COUNT(*) AS total_records,	
    SUM(payment_installments < 0) AS negative_installments,
    SUM(payment_installments = 0) AS zero_installments,    
    MIN(payment_installments) AS minimum_installm,
    MAX(payment_installments) AS maximum_installm    
FROM order_payments
WHERE payment_installments > 0;


-- 5.6  Number of orders with multiple payment records

SELECT COUNT(DISTINCT order_id) as selected_records 
FROM(
SELECT
	*,
	ROW_NUMBER() OVER (PARTITION BY order_id) as rn
FROM order_payments
) subq1
WHERE rn > 1;




-- 5.6  Whether payment values add up consistently at the order level
-- 
WITH payments_t as(
SELECT order_id,
	SUM(payment_value) as total_payment
	FROM order_payments
	GROUP BY order_id
),
order_it as (
SELECT order_id,
	SUM(price + freight_value) as total_price
	FROM order_items
	GROUP BY order_id
),
match_df as (
SELECT p.order_id as id_p,
	p.total_payment,
	o.order_id as id_o,
	o.total_price,
	ROUND(p.total_payment - o.total_price,2) as Diff
	FROM payments_t p
	LEFT JOIN order_it o 
	ON p.order_id = o.order_id
)
-- SELECT SUM(CASE WHEN Diff > 0 THEN 1 ELSE 0 END) as  total_diff_records_pos,
-- SUM(CASE WHEN Diff < 0 THEN 1 ELSE 0 END) as  total_diff_records_neg
-- FROM match_df 
-- 
-- SELECT
--     SUM(CASE
--         WHEN ABS(Diff) <= 0.01 THEN 1
--         ELSE 0
--     END) AS matching_orders,
-- 
--     SUM(CASE
--         WHEN Diff > 0.01 THEN 1
--         ELSE 0
--     END) AS payment_higher_orders,
-- 
--     SUM(CASE
--         WHEN Diff < -0.01 THEN 1
--         ELSE 0
--     END) AS payment_lower_orders
-- 
-- FROM match_df;
-- 5.6.1 Count orders without a matching order_items record
SELECT
    COUNT(*) AS unclassified_records
FROM match_df
WHERE total_price IS NULL;

-- Display those orders for observation
WITH payments_t AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY order_id
),
order_it AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS total_price
    FROM order_items
    GROUP BY order_id
)
SELECT
    p.order_id,
    p.total_payment,o.order_id as orders_id,
    o.total_price 
FROM payments_t p
LEFT JOIN order_it o
    ON p.order_id = o.order_id
WHERE o.order_id IS NULL;

 
-------- Check whether these orders exist in orders

WITH payments_t AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY order_id
),
order_it AS (
    SELECT DISTINCT order_id
    FROM order_items
)
SELECT
    COUNT(*) AS orders_without_items,
    SUM(o.order_id IS NOT NULL) AS present_in_orders,
    SUM(o.order_id IS NULL) AS missing_from_orders
FROM payments_t p
LEFT JOIN order_it oi
    ON p.order_id = oi.order_id
LEFT JOIN orders o
    ON p.order_id = o.order_id
WHERE oi.order_id IS NULL;


-------------- Whats the order_status of these orders
WITH payments_t AS (
    SELECT order_id, SUM(payment_value) AS total_payment
    FROM order_payments
    GROUP BY order_id
),
order_it AS (
    SELECT order_id
    FROM order_items
    GROUP BY order_id
)
SELECT
    o.order_status,
    COUNT(*) AS order_count,o
	    ROUND(SUM(p.total_payment), 2) AS total_payment_value
FROM payments_t p
LEFT JOIN order_it oi
    ON p.order_id = oi.order_id
JOIN orders o
    ON p.order_id = o.order_id
WHERE oi.order_id IS NULL
GROUP BY o.order_status
ORDER BY order_count DESC;





-- 5.7  Referential integrity with orders

SELECT SUM(o.order_id IS NULL) as orphan_order_id 
FROM order_payments p 
LEFT JOIN orders o 
	ON p.order_id = o.order_id;



-- ============================================================
-- 06. DATA PROFILING: ORDER_REVIEWS
-- Purpose: Validate Reviews for various orders
-- Also validate dates for creation and answer 
-- ============================================================

-- 6.1 Checking if combaination of review_id and order_id are uniques
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT review_id, order_id)
        AS unique_order_review_combinations,
    COUNT(*) - COUNT(DISTINCT review_id, order_id)
        AS duplicate_combinations
FROM order_reviews;



-- 6.2 Checking for Null values in order_reviews table

SELECT 
	COUNT(*) as total_records,
	SUM(review_id IS NULL) as null_reviews,
	SUM(order_id IS NULL) as null_orders,
	SUM(review_score IS NULL) as null_score,
	SUM(review_comment_title IS NULL) as null_comments,
	SUM(review_comment_message IS NULL) as null_messages,
	SUM(review_creation_date IS NULL) as null_creation,
	SUM(review_answer_timestamp IS NULL) as null_answer
FROM order_reviews;


-- 6.3 checking distribution of review_score 


SELECT
	review_score,
	COUNT(*) as records,
	ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage_of_total
FROM order_reviews
GROUP BY review_score 
ORDER BY records ASC;


-- 6.4 checking if review_answer is before review_creation


SELECT
	COUNT(*) as total_records,
	SUM(CASE 
	WHEN review_answer_timestamp < review_creation_date 
	THEN 1 ELSE 0
	END
	) as date_before_creation
FROM order_reviews;




-- 6.5 Checking if every order_id in reviews exists in orders


-- checking which orders do not have review_id
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(o1.order_id IS NULL) AS orders_without_reviews
FROM orders o
LEFT JOIN order_reviews o1
    ON o.order_id = o1.order_id;

-- checking which order_id in order_reviews are not present in orders tables
SELECT
	SUM(o1.order_id IS NOT NULL) as total_review_id,
	SUM(o.order_id IS NULL) as reviews_without_matching_order
	FROM order_reviews o
	LEFT JOIN orders o1 
	ON o1.order_id = o.order_id;
	
	
	
-- 6.6 Count how many orders have multiple reviews 

-- calculating how many orders have multiple reviews 	
	
SELECT 
	COUNT(*) as multiple_reviews,MAX(t.total_review ) as max_reviews
	FROM (
	SELECT order_id,COUNT(review_id) as total_review
	FROM order_reviews
	GROUP BY order_id
	) t WHERE t.total_review > 1;	

-- checking how many orders which have multiple reviews have different review scores

SELECT COUNT(*) AS total_conflicting_orders
FROM (
    SELECT order_id
    FROM order_reviews
    GROUP BY order_id
    HAVING COUNT(DISTINCT review_score) > 1
) AS subquery;
	
	

-- 6.7 Reviewing comment Validation

--  Check whether comment titles or messages contain empty strings rather than NULLs.

SELECT
	SUM(CASE WHEN review_comment_title IS NULL THEN 1 ELSE 0 End) as null_title,
	SUM(CASE WHEN TRIM(review_comment_title) = "" THEN 1 ELSE 0 End) as empty_title,
	SUM(CASE WHEN review_comment_message IS NULL THEN 1 ELSE 0 End) as null_message,
	SUM(CASE WHEN TRIM(review_comment_message) = "" THEN 1 ELSE 0 End) as empty_message
FROM order_reviews;


-- 6.8 Date Validation with respect to orders

-- Review creation before purchase: ALL orders
SELECT
    SUM(t.review_creation_date < o.order_purchase_timestamp)
        AS creation_before_purchase
FROM orders o
LEFT JOIN order_reviews t
    ON o.order_id = t.order_id;


-- Review creation before delivery: DELIVERED orders only
SELECT
    SUM(t.review_creation_date < o.order_delivered_customer_date)
        AS creation_before_delivery
FROM orders o
LEFT JOIN order_reviews t
    ON o.order_id = t.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL;


-- records where the review creation date is before purchase date

SELECT
	o.order_id,
	o.order_status, 
	o.order_purchase_timestamp ,
	o.order_delivered_customer_date ,
	t.review_creation_date 
FROM orders o
LEFT JOIN order_reviews t
    ON o.order_id = t.order_id
WHERE t.review_creation_date < o.order_purchase_timestamp;



-- records where the review creation date is before delivery date

SELECT
	o.order_id,
	o.order_status,
	o.order_purchase_timestamp ,
	o.order_delivered_customer_date ,
	t.review_creation_date 
FROM orders o
LEFT JOIN order_reviews t
    ON o.order_id = t.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
	AND t.review_creation_date < o.order_delivered_customer_date;


-- Checking now with review_answer_date before order purchase timestamp


SELECT
	SUM(o.order_purchase_timestamp > t.review_answer_timestamp ) as reviews_before_purchase		
FROM orders o 
LEFT JOIN order_reviews t 
ON o.order_id = t.order_id ;



-- Checking now with review_answer_date before order customer delivery timestamp
SELECT	
	SUM(o.order_delivered_customer_date  > t.review_answer_timestamp ) as reviews_before_delivery	
FROM orders o 
LEFT JOIN order_reviews t 
ON o.order_id = t.order_id 
WHERE o.order_status ='delivered' AND o.order_delivered_customer_date IS NOT NULL;






-- ============================================================
-- 07. DATA PROFILING: PRODUCTS
-- Purpose: Validate product attributes, numerical values,
--          product relationships and category translations.
-- ============================================================


-- 7.1 PRODUCT CATEGORY DISTRIBUTION

SELECT
    product_category_name,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage_of_total
FROM products
GROUP BY product_category_name
ORDER BY total_records ASC;


-- 7.2 IDENTIFY BLANK OR EMPTY CATEGORY NAMES

SELECT
    COUNT(*) AS empty_category_records
FROM products
WHERE product_category_name IS NOT NULL
  AND TRIM(product_category_name) = '';


-- 7.3 PRODUCT ID UNIQUENESS

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT product_id) AS unique_product_ids,
    COUNT(*) - COUNT(DISTINCT product_id) AS duplicate_product_ids
FROM products;


-- 7.4 NUMERICAL VALUE VALIDATION
-- Check zero and negative values in populated attributes.

SELECT
    SUM(product_name_lenght < 0) AS negative_name_length,
    SUM(product_name_lenght = 0) AS zero_name_length,

    SUM(product_description_lenght < 0) AS negative_description_length,
    SUM(product_description_lenght = 0) AS zero_description_length,

    SUM(product_photos_qty < 0) AS negative_photos_qty,
    SUM(product_photos_qty = 0) AS zero_photos_qty,

    SUM(product_weight_g < 0) AS negative_weight,
    SUM(product_weight_g = 0) AS zero_weight,

    SUM(product_length_cm < 0) AS negative_length,
    SUM(product_length_cm = 0) AS zero_length,

    SUM(product_height_cm < 0) AS negative_height,
    SUM(product_height_cm = 0) AS zero_height,

    SUM(product_width_cm < 0) AS negative_width,
    SUM(product_width_cm = 0) AS zero_width
FROM products;


-- 7.5 EXTREME NUMERICAL VALUES
-- Inspect minimum and maximum values of populated attributes.

SELECT
    MIN(product_name_lenght) AS min_name_length,
    MAX(product_name_lenght) AS max_name_length,

    MIN(product_description_lenght) AS min_description_length,
    MAX(product_description_lenght) AS max_description_length,

    MIN(product_photos_qty) AS min_photos_qty,
    MAX(product_photos_qty) AS max_photos_qty,

    MIN(product_weight_g) AS min_weight,
    MAX(product_weight_g) AS max_weight,

    MIN(product_length_cm) AS min_length,
    MAX(product_length_cm) AS max_length,

    MIN(product_height_cm) AS min_height,
    MAX(product_height_cm) AS max_height,

    MIN(product_width_cm) AS min_width,
    MAX(product_width_cm) AS max_width
FROM products;


-- 7.6 CHECK MISSING ATTRIBUTE OVERLAP
-- Check whether the same products have missing attributes.

SELECT
    COUNT(*) AS total_products,

    SUM(
        product_name_lenght IS NULL
        AND product_description_lenght IS NULL
        AND product_photos_qty IS NULL
    ) AS all_three_missing,

    SUM(
        (product_name_lenght IS NULL)
        + (product_description_lenght IS NULL)
        + (product_photos_qty IS NULL) > 0
    ) AS at_least_one_missing,

    SUM(
        product_weight_g IS NULL
        AND product_length_cm IS NULL
        AND product_height_cm IS NULL
        AND product_width_cm IS NULL
    ) AS all_four_physical_attributes_missing,

    SUM(
        (product_weight_g IS NULL)
        + (product_length_cm IS NULL)
        + (product_height_cm IS NULL)
        + (product_width_cm IS NULL) > 0
    ) AS at_least_one_physical_attribute_missing

FROM products;


-- 7.7 REFERENTIAL INTEGRITY
-- Check whether every product in order_items exists in products.

SELECT
    COUNT(DISTINCT oi.product_id) AS unique_item_product_ids,
    COUNT(DISTINCT CASE
        WHEN p.product_id IS NULL THEN oi.product_id
    END) AS missing_product_ids
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id;


-- 7.8 PRODUCT CATEGORIES MISSING FROM TRANSLATION TABLE
-- Count distinct missing categories and affected product records.

SELECT
    COUNT(DISTINCT p.product_category_name) AS missing_categories,
    COUNT(*) AS affected_product_records
FROM products p
LEFT JOIN category_name_translation cnt
    ON p.product_category_name = cnt.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND cnt.product_category_name IS NULL;


-- 7.8.1 IDENTIFY THE MISSING CATEGORIES

SELECT DISTINCT
    p.product_category_name
FROM products p
LEFT JOIN category_name_translation cnt
    ON p.product_category_name = cnt.product_category_name
WHERE p.product_category_name IS NOT NULL
  AND cnt.product_category_name IS NULL
ORDER BY p.product_category_name;


-- 7.9 CHECK DUPLICATE CATEGORY NAMES IN TRANSLATION TABLE

SELECT
    product_category_name,
    COUNT(*) AS duplicate_count
FROM category_name_translation
GROUP BY product_category_name
HAVING COUNT(*) > 1;


-- 7.9.1 CHECK DUPLICATE ENGLISH TRANSLATIONS

SELECT
    product_category_name_english,
    COUNT(*) AS duplicate_count
FROM category_name_translation
GROUP BY product_category_name_english
HAVING COUNT(*) > 1;


-- 7.10 CHECK FOR UNUSED CATEGORIES IN TRANSLATION TABLE
-- Identify translation entries without a matching product.

SELECT
    COUNT(*) AS unused_translation_categories
FROM category_name_translation cnt
LEFT JOIN products p
    ON cnt.product_category_name = p.product_category_name
WHERE p.product_category_name IS NULL;


-- 7.10.1 IDENTIFY THE UNUSED TRANSLATION CATEGORIES

SELECT
    cnt.product_category_name,
    cnt.product_category_name_english
FROM category_name_translation cnt
LEFT JOIN products p
    ON cnt.product_category_name = p.product_category_name
WHERE p.product_category_name IS NULL;




-- ============================================================
-- 08. DATA PROFILING: Sellers
-- Purpose: Validate Seller attributes, numerical values,
--          seller relationships.
-- ============================================================




-- 8.1 IDENTIFY BLANK OR EMPTY Cells

-- Identify Blank or Empty cells in seller city
SELECT
    COUNT(*) AS empty_city_records
FROM sellers
WHERE seller_city IS NOT NULL
  AND TRIM(seller_city ) = '';


-- Identify Blank or Empty cells in seller state
SELECT
    COUNT(*) AS empty_state_records
FROM sellers
WHERE seller_state IS NOT NULL
  AND TRIM(seller_state) = '';



-- 8.2 Seller State DISTRIBUTION

SELECT
    s.seller_state ,
    COUNT(*) AS total_records,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
        2
    ) AS percentage_of_total
FROM sellers s 
GROUP BY s.seller_state 
ORDER BY total_records ASC;



-- 8.3 Inconsistent city/State formatting  
-- Leading/trailing spaces

SELECT 
	SUM(s.seller_city <> TRIM(s.seller_city)) AS city_space_issue,
	SUM(s.seller_state <> TRIM(s.seller_state)) AS state_space_issue
FROM sellers s; 


-- Inconsistent capitalization for city
SELECT
    LOWER(TRIM(seller_city)) AS normalized_city,
    COUNT(DISTINCT seller_city) AS different_formats,
    GROUP_CONCAT(DISTINCT seller_city) AS original_formats
FROM sellers
GROUP BY LOWER(TRIM(seller_city))
HAVING COUNT(DISTINCT seller_city) > 1;


-- Inconsistent capitalization for state
SELECT
    LOWER(TRIM(seller_state)) AS normalized_state,
    COUNT(DISTINCT seller_state) AS different_formats,
    GROUP_CONCAT(DISTINCT seller_state) AS original_formats
FROM sellers
GROUP BY LOWER(TRIM(seller_state))
HAVING COUNT(DISTINCT seller_state) > 1;


-- 8.4 Check to see if every seller in order_items exits in sellers Table

SELECT
    COUNT(DISTINCT oi.seller_id ) AS unique_seller_ids,
    COUNT(DISTINCT CASE
        WHEN s.seller_id  IS NULL THEN oi.seller_id 
    END) AS missing_seller_ids
FROM order_items oi
LEFT JOIN sellers s 
    ON oi.seller_id = s.seller_id ;

-- 8.5 Check to see sellers without order_items

SELECT
    COUNT(DISTINCT s.seller_id ) AS unique_seller_ids,
    COUNT(DISTINCT CASE
        WHEN oi.seller_id  IS NULL THEN s.seller_id 
    END) AS sellers_without_items
FROM sellers s
LEFT JOIN order_items oi  
    ON oi.seller_id = s.seller_id ;


-- 8.6 Number of orders and items per seller

SELECT s.seller_id,
	COUNT(DISTINCT oi.order_id) as order_qty,
	COUNT(oi.order_item_id ) as items_qty
FROM order_items oi 
LEFT JOIN sellers s 
ON oi.seller_id  = s.seller_id 
GROUP BY s.seller_id ;

	

-- ============================================================
-- 09. DATA PROFILING: geolocation
-- Purpose: Validate zip_codes,latitude,longitude 
-- ============================================================


-- 9.1 ZIP-code prefix validation
-- Check the distribution of ZIP-code prefix lengths
SELECT
    LENGTH(geolocation_zip_code_prefix) AS prefix_length,
    COUNT(*) AS total_records
FROM geolocation
GROUP BY LENGTH(geolocation_zip_code_prefix)
ORDER BY prefix_length;

-- Identify prefixes containing non-numeric characters
SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS total_records
FROM geolocation
WHERE geolocation_zip_code_prefix NOT REGEXP '^[0-9]+$'
GROUP BY geolocation_zip_code_prefix;


-- As Brazilian zip codes have 5 digits we need to find the reason for lenght 4

-- looking at some examples of lenght 4 zip code prefix
SELECT
    geolocation_zip_code_prefix,
    COUNT(*) AS total_records
FROM geolocation
WHERE LENGTH(geolocation_zip_code_prefix) = 4
GROUP BY geolocation_zip_code_prefix
ORDER BY total_records DESC
LIMIT 20;


-- check whether all four-digit prefixes fall within the range 00000–09999 after padding, which would be consistent with leading-zero removal.
SELECT
    COUNT(DISTINCT geolocation_zip_code_prefix) AS four_digit_prefixes,
    COUNT(DISTINCT LPAD(geolocation_zip_code_prefix, 5, '0')) AS padded_prefixes
FROM geolocation
WHERE LENGTH(geolocation_zip_code_prefix) = 4;

-- checking the datatype for geolocation table
DESCRIBE geolocation;

-- 9.2 Validating latitude and longitude values

-- Checks for latitude to see if its between -90 to +90

SELECT
    COUNT(*) AS invalid_latitude_records
FROM geolocation
WHERE geolocation_lat < -90
   OR geolocation_lat > 90;

-- Checks for longitude being between -180 to 180

SELECT
    COUNT(*) AS invalid_longitude_records
FROM geolocation
WHERE geolocation_lng < -180
   OR geolocation_lng > 180;

-- Checks for zero values in latitude and longitude

SELECT
    SUM(geolocation_lat = 0) AS zero_latitude_records,
    SUM(geolocation_lng = 0) AS zero_longitude_records,
    SUM(geolocation_lat = 0 AND geolocation_lng = 0) AS both_zero_records
FROM geolocation;


-- 9.3 Validating City and State Formatting

-- checking for blank or white spaces only city 

SELECT 
	COUNT(*) as missing_city
FROM geolocation g 
WHERE TRIM(g.geolocation_city) ="";

-- checking for blank or white spaces only state
SELECT 
	COUNT(*) as missing_state
FROM geolocation g 
WHERE TRIM(g.geolocation_state) ="";

-- Checking for leading and trailing spaces
SELECT
    SUM(geolocation_city <> TRIM(geolocation_city)) AS city_space_issues,
    SUM(geolocation_state <> TRIM(geolocation_state)) AS state_space_issues
FROM geolocation;


-- Inconsistent capitalization for city
SELECT
    LOWER(TRIM(geolocation_city )) AS normalized_city,
    COUNT(DISTINCT geolocation_city ) AS different_formats,
    GROUP_CONCAT(DISTINCT geolocation_city ) AS original_formats
FROM geolocation 
GROUP BY LOWER(TRIM(geolocation_city ))
HAVING COUNT(DISTINCT geolocation_city ) > 1;


-- Inconsistent capitalization for state
SELECT
    LOWER(TRIM(geolocation_state )) AS normalized_state,
    COUNT(DISTINCT geolocation_state ) AS different_formats,
    GROUP_CONCAT(DISTINCT geolocation_state ) AS original_formats
FROM geolocation
GROUP BY LOWER(TRIM(geolocation_state ))
HAVING COUNT(DISTINCT geolocation_state ) > 1;


-- Check Whether each ZIP-code prefix maps to multiple city/state combinations.

SELECT
    geolocation_zip_code_prefix,
    COUNT(DISTINCT CONCAT(
        LOWER(TRIM(geolocation_city)), '|',
        UPPER(TRIM(geolocation_state))
    )) AS city_state_combinations,
    COUNT(DISTINCT geolocation_city) AS distinct_cities,
    COUNT(DISTINCT geolocation_state) AS distinct_states
FROM geolocation
GROUP BY geolocation_zip_code_prefix
HAVING city_state_combinations > 1
ORDER BY city_state_combinations DESC;



-- ============================================================
-- 10. DATA PROFILING: category_name_translation
-- Purpose: Validate product_category_name,product_category_name_translation
-- ============================================================


-- 10.1 Validate category names and translations

-- check for blank or white spaces in category names

SELECT COUNT(*) as blank_category_names
FROM category_name_translation cnt 
WHERE TRIM(cnt.product_category_name ) = "";

-- check for blank or white spaces in english category names

SELECT COUNT(*) as english_category_names
FROM category_name_translation cnt 
WHERE TRIM(cnt.product_category_name_english ) = "";



-- Inconsistent capitalization for category_name
SELECT
    LOWER(TRIM(product_category_name  )) AS normalized_cat_name,
    COUNT(DISTINCT product_category_name ) AS different_formats,
    GROUP_CONCAT(DISTINCT product_category_name  ) AS original_formats
FROM category_name_translation 
GROUP BY LOWER(TRIM(product_category_name  ))
HAVING COUNT(DISTINCT product_category_name  ) > 1;


-- Inconsistent capitalization for state
SELECT
    LOWER(TRIM(product_category_name_english  )) AS normalized_cat_name_english,
    COUNT(DISTINCT product_category_name_english  ) AS different_formats,
    GROUP_CONCAT(DISTINCT product_category_name_english  ) AS original_formats
FROM category_name_translation
GROUP BY LOWER(TRIM(product_category_name_english  ))
HAVING COUNT(DISTINCT product_category_name_english  ) > 1;

-- Duplicate mappings or multiple English translations for the same Portuguese category.
SELECT 	
	product_category_name ,
	COUNT(DISTINCT product_category_name_english ) as count_of_tanslation
FROM category_name_translation
GROUP BY product_category_name 
HAVING count_of_tanslation > 1;


-- Duplicate mappings or multiple Portuguese category for the same English translations.
SELECT
    product_category_name_english,
    COUNT(DISTINCT product_category_name) AS portuguese_categories
FROM category_name_translation
GROUP BY product_category_name_english
HAVING COUNT(DISTINCT product_category_name) > 1;


-- ============================================================
-- 11. DATA PROFILING: customers
-- Purpose: Validate product_category_name,product_category_name_translation
-- ============================================================


-- 11.1 Check to if every customer id referenced in orders exists in customers

SELECT
	COUNT(*) as total_orders,
	SUM(c.customer_id IS NULL) as missing_customer_id 
FROM orders o
LEFT JOIN customers c
ON o.customer_id = c.customer_id;


-- 11.2 Checking for blank or white spaces in customer city and state

-- checking for blank or white spaces for customer city 

SELECT 
	COUNT(*) as missing_city
FROM customers c  
WHERE TRIM(c.customer_city ) ="";

-- checking for blank or white spaces only state
SELECT 
	COUNT(*) as missing_state
FROM customers c  
WHERE TRIM(c.customer_state ) ="";


-- Check for leading/trailing spaces in customer city and state
SELECT
    SUM(customer_city <> TRIM(customer_city )) AS city_space_issues,
    SUM(customer_state  <> TRIM(customer_state )) AS state_space_issues
FROM customers;


-- Inconsistent capitalization for city
SELECT
    LOWER(TRIM(customer_city )) AS normalized_city,
    COUNT(DISTINCT customer_city  ) AS different_formats,
    GROUP_CONCAT(DISTINCT customer_city ) AS original_formats
FROM customers 
GROUP BY LOWER(TRIM(customer_city  ))
HAVING COUNT(DISTINCT customer_city  ) > 1;


-- Inconsistent capitalization for state
SELECT
    LOWER(TRIM(customer_state )) AS normalized_state,
    COUNT(DISTINCT customer_state ) AS different_formats,
    GROUP_CONCAT(DISTINCT customer_state ) AS original_formats
FROM customers
GROUP BY LOWER(TRIM(customer_state  ))
HAVING COUNT(DISTINCT customer_state  ) > 1;


-- Check Whether each ZIP-code prefix maps to multiple city/state combinations.

SELECT
    customer_zip_code_prefix ,
    COUNT(DISTINCT CONCAT(
        LOWER(TRIM(customer_city )), '|',
        UPPER(TRIM(customer_state ))
    )) AS city_state_combinations,
    COUNT(DISTINCT customer_city ) AS distinct_cities,
    COUNT(DISTINCT customer_state ) AS distinct_states
FROM customers
GROUP BY customer_zip_code_prefix 
HAVING city_state_combinations > 1
ORDER BY city_state_combinations DESC;



-- 11.3 ZIP-code prefix validation
-- Check the distribution of ZIP-code prefix lengths
SELECT
    LENGTH(customer_zip_code_prefix ) AS prefix_length,
    COUNT(*) AS total_records
FROM customers
GROUP BY LENGTH(customer_zip_code_prefix )
ORDER BY prefix_length;

-- Identify prefixes containing non-numeric characters
SELECT
    customer_zip_code_prefix ,
    COUNT(*) AS total_records
FROM customers
WHERE customer_zip_code_prefix  NOT REGEXP '^[0-9]+$'
GROUP BY customer_zip_code_prefix ;


-- Identifying datatype for customer zip code prefix
DESCRIBE customers;


-- Customers referential integrity check
SELECT
    COUNT(*) AS total_orders,
    SUM(c.customer_id IS NULL) AS missing_customer_records
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id;







