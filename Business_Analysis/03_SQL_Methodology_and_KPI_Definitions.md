# SQL Methodology & KPI Definitions

## 1. Overview

SQL was used to inspect the source data, validate data quality, prepare analysis-ready datasets, calculate business metrics and create reusable analytical views for Tableau.

The analysis was developed using MySQL in the `olist` database.

The SQL workflow followed four broad stages:

1. Data profiling and quality validation.
2. Preparation of shared analytical datasets.
3. Business-specific aggregation and KPI calculation.
4. Validation of final datasets before using them in Tableau.

The objective was to maintain appropriate data granularity, avoid incorrect aggregations and create datasets aligned with the business questions of each dashboard.

## 2. Source Data and Data Profiling

The project uses the Olist Brazilian E-Commerce Public Dataset.

The SQL profiling script examines the following source tables:

- `orders`
- `order_items`
- `order_payments`
- `order_reviews`
- `products`
- `sellers`
- `customers`
- `geolocation`
- `category_name_translation`

The profiling process includes:

- Reviewing table structures and column data types.
- Checking total records and distinct identifiers.
- Identifying missing and NULL values.
- Checking duplicate records and identifier uniqueness.
- Validating numerical values, including zero and negative values where relevant.
- Checking date sequences and invalid date relationships.
- Validating relationships between tables and unmatched foreign keys.
- Reviewing product category translations.
- Checking geographical attributes such as ZIP-code prefixes, latitude, longitude, city and state.

These checks helped identify potential data-quality issues before using the data for business analysis.

## 3. Shared Data Preparation

### 3.1 Orders Analysis

**View:** `orders_analysis`

**Grain:** One row per order.

This is a shared analytical dataset used by multiple business areas.

It combines:

- Order information from `orders`.
- Customer information from `customers`.
- Order-level merchandise value derived from `order_items`.

The order-item table is first aggregated by `order_id` to calculate total merchandise value. This aggregated result is then joined to orders.

This approach prevents multiple order-item records from duplicating order-level records.

The view also includes customer identifiers, order status, purchase and fulfilment timestamps, estimated delivery date, customer city and customer state.

### 3.2 Reviews Analysis

**View:** `reviews_analysis`

**Grain:** One row per review record.

The view combines `order_reviews` with `orders` using `order_id`.

It retains review identifiers, review scores and review timestamps, along with relevant order information.

This allows review performance to be analysed alongside order activity and purchase dates.

## 4. Sales & Revenue Dataset

**View:** `sales_analysis`

**Grain:** One row per order item.

The view combines:

- `order_items`
- `orders`
- `products`
- `category_name_translation`
- `customers`
- `sellers`

It includes product and seller identifiers, item price, freight value, order status, purchase timestamp, customer information and seller information.

The purchase month is derived from `order_purchase_timestamp`.

Product category names are standardised using the English translation where available. The SQL uses `COALESCE` to fall back to the original product category when an English translation is unavailable.

This dataset provides the item-level foundation for sales, product, category and seller analysis.

## 5. Executive Overview Methodology

The Executive Overview combines several monthly datasets into a consolidated reporting view.

### Main views

| View | Grain | Purpose |
|---|---|---|
| `monthly_order_metrics` | One row per month | Order volume and merchandise value |
| `customer_first_purchase` | One row per customer | Identify first purchase month |
| `monthly_customer_metrics` | One row per month | New and returning customer activity |
| `monthly_delivery_metrics` | One row per month | Delivery performance |
| `monthly_review_metrics` | One row per month | Review performance |
| `executive_overview` | One row per month | Consolidated executive reporting |

### Important calculations

**Gross Merchandise Value (GMV)**

The monthly order metrics use the sum of order-level merchandise value:

`GMV = SUM(total_order_value)`

**Delivered Merchandise Sales**

Only merchandise value associated with delivered orders is included:

`Delivered Merchandise Sales = SUM(total_order_value for delivered orders)`

**Returning Customer Rate**

The monthly customer view identifies customers whose first purchase month is earlier than the current purchase month.

`Returning Customer Rate = Returning Customers / Unique Customers`

**Delivery Rate**

The monthly delivery view calculates on-time and late delivery records against eligible delivered orders.

**Negative Review Percentage**

`Negative Review Percentage = Reviews with score below 3 / Total Reviews × 100`

### Consolidation

The final `executive_overview` view combines monthly order, customer, delivery and review metrics using `purchase_month`.

The monthly datasets are aggregated before being joined. This keeps the final reporting dataset at monthly grain.

## 6. Customer Analytics Methodology

Customer analytics uses a consistent eligible-order definition for purchase frequency and cohort analysis.

**Eligibility rule:** Orders with statuses `canceled` and `unavailable` are excluded.

This rule is used in the relevant customer purchase-frequency and cohort calculations.

### Main views

| View | Grain | Purpose |
|---|---|---|
| `customer_first_eligible_purchase` | One row per customer | First eligible purchase |
| `customer_cohort_activity` | One row per customer per active month | Monthly customer activity |
| `customer_purchase_frequency` | One row per customer | Eligible order frequency |
| `customer_cohort_retention` | One row per cohort and month offset | Cohort retention |
| `customer_cohort_retention_matrix` | One row per cohort and month offset | Complete retention matrix |
| `monthly_customer_metrics_eligible` | One row per month | New and returning customers |

### Purchase Frequency

Eligible orders are counted at customer level.

Customers are grouped into:

- 1 order
- 2 orders
- 3 orders
- 4 orders
- 5+ orders

### Customer Cohorts

Each customer is assigned to a cohort based on the month of their first eligible purchase.

Monthly activity is measured relative to that first purchase month.

`Months Elapsed = Difference between Purchase Month and First Eligible Purchase Month`

Month 0 represents the customer's first eligible purchase month.

### Retention Rate

`Retention Rate = Retained Customers in a Cohort Month / Original Cohort Size × 100`

The cohort retention matrix uses a reporting-period control table to restrict the matrix to months marked complete.

This prevents incomplete reporting periods from being treated as fully observed customer activity.

## 7. Product & Seller Performance Methodology

The Product & Seller Performance analysis uses the `sales_analysis` view as its source.

### Main views

| View | Grain | Purpose |
|---|---|---|
| `product_performance` | One row per product | Product-level performance |
| `category_performance` | One row per category | Category-level performance |
| `seller_performance` | One row per seller | Seller-level performance |

### Product Performance

The product-level aggregation calculates:

- Units sold.
- Number of distinct orders.
- Gross merchandise value.
- GMV contribution.
- Average selling price.
- Number of unique sellers.

### Category Performance

The category-level aggregation calculates:

- Units sold.
- Number of distinct orders.
- Gross merchandise value.
- GMV contribution.
- Average selling price.
- Number of unique products.
- Number of unique sellers.

Missing product categories are grouped under `Uncategorized`.

### Seller Performance

The seller-level aggregation calculates:

- Units sold.
- Number of distinct orders.
- Gross merchandise value.
- GMV contribution.
- Average selling price.
- Number of unique products.
- Number of unique categories.

### Product and Seller Display IDs

The SQL creates readable display identifiers using `ROW_NUMBER()` ordered by the original identifiers.

These display identifiers make Tableau labels easier to read while preserving the original product and seller IDs in the analytical datasets.

The display numbering is based on the current dataset and may change if the underlying records change.

## 8. Delivery & Operations Methodology

Delivery analysis is based on eligible delivered orders.

### Main views

| View | Grain | Purpose |
|---|---|---|
| `delivery_reliability` | One row per eligible delivered order | Delivery performance |
| `operational_efficiency_metrics` | One row per fulfilment stage | Fulfilment duration |
| `state_delivery_performance` | One row per customer state | Geographical delivery performance |
| `seller_delivery_performance` | One row per seller | Seller-associated delivery performance |
| `monthly_delivery_metrics` | One row per purchase month | Monthly delivery trends |

### Delivery Eligibility

The `delivery_reliability` view includes orders that:

- Have `delivered` status.
- Have a purchase timestamp.
- Have an actual delivery timestamp.
- Have an estimated delivery timestamp.
- Have a valid sequence where purchase time is not later than delivery time.

### Actual Delivery Duration

`Actual Delivery Days = Actual Delivery Timestamp − Purchase Timestamp`

The SQL calculates the duration in days using `TIMESTAMPDIFF`.

### Estimated Delivery Duration

`Estimated Delivery Days = Estimated Delivery Timestamp − Purchase Timestamp`

### Delivery Deviation

`Delivery Deviation Days = Actual Delivery Date − Estimated Delivery Date`

A positive deviation indicates a late delivery. A negative deviation indicates delivery before the estimated date.

### Delivery Status

An order is classified as:

- **On Time:** Actual delivery date is on or before the estimated delivery date.
- **Delayed:** Actual delivery date is after the estimated delivery date.

The comparison is based on calendar dates rather than exact timestamps.

### Delay Severity

Delayed orders are also grouped into three deviation ranges:

- Less than 10 days.
- Between 10 and 30 days.
- More than 30 days.

### Operational Efficiency

The `operational_efficiency_metrics` view evaluates three fulfilment stages:

1. Purchase to Approval.
2. Approval to Carrier.
3. Carrier to Customer.

The view calculates eligible order counts and average, median, minimum and maximum stage durations.

Only records with valid timestamps and chronological sequences are included for each stage.

### Geographical Performance

The `state_delivery_performance` view aggregates delivery performance by customer state.

It includes total orders, on-time orders, delayed orders, delivery rates and average actual delivery duration.

### Seller Delivery Performance

The seller delivery view first creates distinct order-seller combinations before aggregating delivery performance.

This avoids counting the same order multiple times for the same seller when an order contains multiple items from that seller.

## 9. Payments Analytics Methodology

Payment analysis uses `order_payments` and `orders`.

The analysis distinguishes between payment records and orders because an order can contain multiple payment records.

### Main views

| View | Grain | Purpose |
|---|---|---|
| `payment_method_performance` | One row per payment method | Payment method contribution |
| `order_payment_summary` | One row per order | Order-level payment summary |
| `payment_installment_analysis` | One row per payment method and instalment count | Instalment distribution |
| `monthly_payment_trends` | One row per month and payment method | Monthly payment trends |

### Payment Method Performance

The view calculates:

- Total payment records.
- Distinct orders.
- Minimum payment value.
- Maximum payment value.
- Average payment value.
- Median payment value.
- Total payment value.
- Payment value share.

### Multiple Payment Records

The `order_payment_summary` view aggregates payment records at order level.

It calculates:

- Total payment records.
- Number of distinct payment methods.
- Total order payment value.

This distinction is important because multiple payment records do not necessarily mean multiple distinct payment methods.

### Payment Instalments

The `payment_installment_analysis` view groups payment records by payment method and instalment count.

It calculates record counts and payment value statistics for each combination.

`payment_sequential` represents the sequence of payment records within an order. It is not the instalment number.

`payment_installments` represents the instalment count associated with an individual payment record.

### Monthly Payment Trends

Monthly payment trends use the order purchase timestamp because the payment table does not contain an actual payment timestamp.

Therefore, purchase month is used as a time reference or proxy for payment activity.

The view calculates payment record counts, payment value, average payment per record, payment value share within each month and distinct orders.

## 10. KPI Definitions

The following definitions describe the principal metrics used across the analytical datasets.

| KPI | Definition |
|---|---|
| Total Orders | Count of distinct orders or order records at order grain |
| Delivered Orders | Orders with delivered status |
| GMV | Sum of order merchandise value |
| Delivered Merchandise Sales | Merchandise value from delivered orders |
| Unique Customers | Count of distinct customer identifiers at the selected reporting grain |
| Returning Customers | Customers whose first eligible purchase occurred before the current purchase month |
| Returning Customer Rate | Returning customers divided by unique customers |
| Units Sold | Count of order-item records |
| Average Selling Price | Merchandise value divided by units sold |
| GMV Contribution | Product, category or seller GMV divided by total GMV |
| Actual Delivery Days | Actual delivery timestamp minus purchase timestamp |
| Delivery Deviation Days | Actual delivery date minus estimated delivery date |
| On-Time Delivery Rate | On-time delivered orders divided by eligible delivered orders |
| Delayed Delivery Rate | Delayed delivered orders divided by eligible delivered orders |
| Average Fulfilment Duration | Average valid duration for the relevant fulfilment stage |
| Average Review Score | Sum of review scores divided by review count |
| Payment Value | Sum of payment record values |
| Payment Value Share | Payment value for a method divided by total payment value |
| Average Payment per Record | Total payment value divided by payment record count |
| Customer Retention Rate | Retained customers divided by original cohort size |

**Important:** KPI denominators depend on the analytical dataset and its eligibility rules. The definitions above should be interpreted at the grain and population specified by the corresponding view.

## 11. Data Validation and Reconciliation

Validation queries are included throughout the SQL scripts.

The validation process checks:

- Row counts and distinct identifier counts.
- Expected view grain and uniqueness.
- Aggregated totals against source-level totals.
- Missing values after joins.
- Reconciliation of order, delivery, review and payment metrics.
- GMV contribution totals.
- Monthly reporting-period uniqueness.
- Payment method shares within each month.
- Delivery stage eligibility and timestamp validity.

These checks help identify incorrect joins, unexpected row multiplication, missing records and aggregation inconsistencies before exporting data to Tableau.

## 12. SQL Techniques Used

The project uses several SQL techniques:

- `LEFT JOIN` and `INNER JOIN` to combine related datasets.
- Common Table Expressions (CTEs) to organise multi-step calculations.
- Subqueries to aggregate data before joining.
- `CASE WHEN` for conditional classifications and KPI calculations.
- `COALESCE` to handle missing category translations.
- Aggregate functions such as `SUM`, `COUNT`, `AVG`, `MIN` and `MAX`.
- Window functions such as `ROW_NUMBER`, `COUNT OVER` and windowed `SUM`.
- Date functions such as `DATE_FORMAT`, `DATEDIFF` and `TIMESTAMPDIFF`.
- Recursive CTEs for generating reporting-month offsets.
- Views to create reusable analytical datasets.

## 13. Data Grain and Aggregation Considerations

Data grain was an important consideration throughout the project.

Different tables represent different levels of detail:

- Orders: order-level.
- Order items: order-item-level.
- Payments: payment-record-level.
- Reviews: review-record-level.
- Product performance: product-level.
- Category performance: category-level.
- Seller performance: seller-level.

Joining tables with different grains without first aggregating them can multiply records and inflate metrics.

For example, directly joining multiple order-item records with multiple payment records can create repeated combinations for the same order.

To avoid this, order-item and payment data are aggregated to the required grain before being combined where necessary.

## 14. Connection to Tableau

The SQL views and analytical datasets are exported as CSV files and used as data sources in Tableau.

The six dashboards present the prepared information through KPI cards, charts, filters and navigation interactions.

SQL is responsible for preparing the analytical datasets and calculating the underlying metrics. Tableau is used to present the results and allow users to explore the information interactively.

The dashboards are designed around the business questions defined in the project rather than around individual source tables.

## 15. Methodology Limitations

- The analysis is based on the available fields and historical records in the public dataset.
- GMV is based on merchandise item prices in the order-level aggregation; it should not automatically be interpreted as total customer payment value.
- Payment value and GMV are separate measures and should not be treated as interchangeable.
- Payment trends use purchase month as a proxy because an actual payment timestamp is not available in the payment table.
- Delivery analysis is restricted to records meeting the defined delivered-order and timestamp eligibility conditions.
- Customer purchase-frequency and cohort analysis excludes canceled and unavailable orders, as defined in the SQL scripts.
- Display IDs are generated for presentation and do not replace the original identifiers.
- Observed associations and patterns do not independently establish causation.

The methodology is intended to make the analysis transparent, reproducible and suitable for business interpretation.