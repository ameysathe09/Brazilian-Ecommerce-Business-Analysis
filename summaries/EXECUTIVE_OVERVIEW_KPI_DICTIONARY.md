# Executive Overview – KPI Dictionary

## 1. Purpose

This document defines the KPIs for the Executive Overview dashboard of the Olist E-Commerce Business Intelligence Project.

The purpose is to establish consistent KPI definitions, calculation logic, data sources, and business interpretations before developing SQL queries and visualisations.

**Target Audience:** CEO, Senior Management, and Business Heads.

**Dashboard Objective:** Provide a high-level view of business performance across sales, orders, customers, operations, and customer satisfaction.

---

## 2. Sales Performance

### 2.1 Gross Merchandise Order Value

- **Business Meaning:** Total value of merchandise ordered by customers, irrespective of the eventual order status.
- **Calculation:** Sum of `price` from all order-item records.
- **Source Tables:** `orders`, `order_items`
- **Relevant Fields:** `order_purchase_timestamp`, `order_id`, `price`
- **Reporting Period:** Order purchase month.

**Calculation Rule:** Attribute the order value to the month in which the order was placed, not the month in which it was delivered.

**Important Note:** This represents merchandise order value, not accounting revenue or cash collected. Orders without corresponding order-item records have unknown merchandise value and should be reported separately rather than silently treated as zero.

### 2.2 Delivered Merchandise Sales

- **Business Meaning:** Total merchandise value associated with orders that have a final recorded status of delivered.
- **Calculation:** Sum of `order_items.price` for orders with status `delivered`.
- **Source Tables:** `orders`, `order_items`
- **Relevant Fields:** `order_status`, `order_purchase_timestamp`, `order_id`, `price`
- **Reporting Period:** Order purchase month.

**Calculation Rule:** An order placed in January but delivered in February contributes to January's delivered merchandise sales.

### 2.3 Month-on-Month Growth

- **Business Meaning:** Measures the percentage change in merchandise order value or delivered merchandise sales compared with the previous month.
- **Calculation:**

  Percentage Growth = ((Current Month Value - Previous Month Value) / Previous Month Value) × 100

- **Source:** Prepared monthly sales dataset.

**Calculation Rule:** Calculate growth separately for Gross Merchandise Order Value and Delivered Merchandise Sales.

**Important Note:** Both metrics are attributed to the purchase month.

---

## 3. Order Performance

### 3.1 Total Orders

- **Business Meaning:** Total number of orders placed by customers.
- **Calculation:** Count of distinct `order_id`.
- **Source Table:** `orders`
- **Relevant Fields:** `order_id`, `order_purchase_timestamp`

### 3.2 Delivered Orders

- **Business Meaning:** Number of orders with a final recorded status of delivered.
- **Calculation:** Count of distinct `order_id` where `order_status = 'delivered'`.
- **Source Table:** `orders`

### 3.3 Delivery Rate

- **Business Meaning:** Percentage of placed orders that are recorded as successfully delivered.
- **Calculation:**

  Delivery Rate = (Delivered Orders / Total Orders) × 100

- **Source Table:** `orders`

**Calculation Rule:** The denominator includes all placed orders, regardless of their final recorded status.

**Important Note:** This is a retrospective delivery rate based on the final status available in the dataset, not a real-time historical delivery rate.

---

## 4. Customer Performance

### 4.1 Unique Customers

- **Business Meaning:** Number of distinct customers who placed orders.
- **Calculation:** Count of distinct `customer_unique_id`.
- **Source Tables:** `orders`, `customers`
- **Relevant Fields:** `customer_id`, `customer_unique_id`

**Calculation Rule:** Use `customer_unique_id` rather than `customer_id` to identify customers consistently across orders.

### 4.2 Repeat Customer Rate

- **Business Meaning:** Percentage of unique customers who placed more than one order.
- **Calculation:**

  Repeat Customer Rate = (Customers with More Than One Order / Total Unique Customers) × 100

- **Source Tables:** `orders`, `customers`
- **Relevant Fields:** `customer_id`, `customer_unique_id`

**Calculation Rule:** Count orders at the unique-customer level using `customer_unique_id`.

**Important Note:** This is an overall historical repeat customer rate. Customers have different observation periods, so this metric should not be used as a fair comparison of retention across customer cohorts. Cohort-based repeat-purchase analysis will be covered in the Customer Analytics dashboard.

---

## 5. Operational Performance

### 5.1 Average Delivery Time

- **Business Meaning:** Average time taken for an order to reach the customer from the moment it was placed.
- **Calculation:**

  Delivery Time = Actual Delivery Timestamp - Order Purchase Timestamp

  Average Delivery Time = Average of individual order delivery times.

- **Source Table:** `orders`
- **Relevant Fields:**
  - `order_purchase_timestamp`
  - `order_delivered_customer_date`
  - `order_status`

**Calculation Rules:**
- Include only orders with status `delivered`.
- Exclude records with missing or invalid timestamps.
- Measure the difference in days.

### 5.2 On-Time Delivery Rate

- **Business Meaning:** Percentage of delivered orders that reached customers on or before the estimated delivery date.
- **Calculation:**

  On-Time Delivery Rate = (Orders Delivered On or Before Estimated Date / Total Eligible Delivered Orders) × 100

- **Source Table:** `orders`
- **Relevant Fields:**
  - `order_status`
  - `order_delivered_customer_date`
  - `order_estimated_delivery_date`

**Calculation Rules:**
- Include only delivered orders.
- Exclude orders with missing actual or estimated delivery dates.
- Delivery on the estimated date is considered on time.

---

## 6. Customer Satisfaction

### 6.1 Average Review Score

- **Business Meaning:** Average rating provided by customers.
- **Calculation:** Sum of valid review scores / Number of valid reviews.
- **Source Table:** `order_reviews`
- **Relevant Fields:** `review_score`

**Calculation Rules:**
- Include valid scores from 1 to 5.
- Exclude NULL scores.
- Calculate at the review level, not the order level.

### 6.2 Negative Review Percentage

- **Business Meaning:** Percentage of reviews indicating a negative customer experience.
- **Calculation:**

  Negative Review Percentage = (Reviews with Score Below 3 / Total Valid Reviews) × 100

- **Source Table:** `order_reviews`
- **Relevant Fields:** `review_score`

**Calculation Rules:**
- Scores of 1 and 2 are classified as negative.
- Scores of 3, 4, and 5 are not classified as negative.
- Calculate at the review level.

---

## 7. General Data and Reporting Considerations

1. **Order Identification:** Use `order_id` as the unique order identifier.
2. **Customer Identification:** Use `customer_unique_id` for unique-customer analysis.
3. **Sales Attribution:** Attribute merchandise order value and delivered merchandise sales to the order purchase month.
4. **Order Status:** Use the final recorded status available in the dataset. The dataset does not contain a complete history of status changes.
5. **Missing Values:** Exclude records where required fields are unavailable, and document their counts.
6. **Join Integrity:** Avoid directly joining multiple one-to-many tables without validating the resulting grain. This can duplicate records and inflate KPIs.
7. **Metric Validation:** Reconcile prepared KPI datasets against source tables before using them in dashboards.

---

## 8. Future Analytical Extensions

The Executive Overview will provide high-level performance indicators. More detailed analysis will be developed in the relevant dashboards:

- Customer cohort analysis and repeat-purchase behaviour.
- Product and seller performance.
- Delivery delays and operational bottlenecks.
- Payment methods and payment behaviour.
- Review trends and customer satisfaction drivers.

---

**Document Status:** Initial KPI definitions – to be validated during data preparation and SQL implementation.

**Project:** Olist E-Commerce Business Intelligence & Analytics Project