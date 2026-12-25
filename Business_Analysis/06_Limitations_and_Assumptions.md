# Limitations & Assumptions

## 1. Introduction

This document describes the limitations, assumptions and data considerations relevant to the Olist E-Commerce Business Intelligence & Analytics Project.

The purpose is to make the analytical approach transparent and ensure that the findings are interpreted within the boundaries of the available dataset.

The analysis is based on the historical Olist Brazilian E-Commerce Public Dataset and does not include Olist's internal operational systems, policies or business context.

---

## 2. Dataset Limitations

### 2.1 Historical Dataset

The dataset contains historical e-commerce transactions primarily from 2016 to 2018.

It represents a limited observation period and should not be treated as an indication of current marketplace performance.

### 2.2 Incomplete Observation Period

The dataset has incomplete records near its end, particularly around September and October 2018.

Consequently, recent-period sales, customer activity and delivery metrics may not represent complete reporting periods.

### 2.3 Limited Business Context

The dataset provides transaction, customer, seller, product, payment, delivery and review information.

However, it does not provide complete internal business context such as:

- Marketing expenditure.
- Customer acquisition cost.
- Seller commission structure.
- Logistics operating costs.
- Profit margins.
- Customer support interactions.
- Internal service-level agreements.

Therefore, the project focuses on observable marketplace performance rather than profitability or complete operational efficiency.

---

## 3. Data Quality Considerations

The data-quality assessment identified several issues that require consideration:

| Data Quality Observation | Records |
|---|---:|
| Orders with at least one checked timestamp-sequence violation | 1,382 |
| Orders with payment records but no corresponding order-item records | 775 |
| Orders with multiple reviews | 547 |
| Products with missing category and descriptive attributes | 610 |

These observations do not necessarily indicate that every affected record is unusable. Their impact depends on the analytical metric and the records included in each query.

### 3.1 Timestamp Inconsistencies

Some orders contain timestamp sequences that do not follow the expected fulfilment chronology.

These records require caution when calculating fulfilment-stage durations and delivery performance.

The relevant analytical views apply eligibility conditions to avoid including records that would produce invalid delivery calculations.

### 3.2 Missing Product Attributes

Some products have missing category or descriptive information.

This affects product classification and category-level reporting.

The Uncategorized group therefore represents products for which a usable translated category was not available in the category analysis.

### 3.3 Multiple Payment Records

An order can have multiple payment records.

Consequently, payment record counts cannot be interpreted as unique order counts.

Payment and order-item data must be aggregated at the appropriate grain before being combined to avoid multiplying monetary values or order counts.

### 3.4 Multiple Reviews

Some orders have multiple review records.

Therefore, review record counts and order counts are not necessarily equivalent.

Review analysis should use the appropriate record-level or order-level aggregation depending on the metric being calculated.

---

## 4. Analytical Assumptions

### 4.1 Order Status Eligibility

Canceled and unavailable orders are excluded from customer purchase-frequency and cohort analysis where the objective is to understand completed purchasing behaviour.

Delivery analysis uses eligible delivered orders with the required timestamps.

Different dashboards may therefore report different order populations and denominators.

### 4.2 GMV Definition

GMV is calculated from merchandise value associated with order items.

Overall GMV includes merchandise value across all recorded order statuses, while delivered GMV is restricted to delivered orders.

GMV should not be interpreted as net revenue or profit because the dataset does not provide the complete financial information required for those measures.

### 4.3 Delivery Classification

Delivery performance is evaluated by comparing actual delivery dates with estimated delivery dates.

Orders delivered after the estimated date are classified as delayed, while orders delivered on or before the estimated date are classified as on time.

The delivery calculations depend on valid timestamps and the eligibility conditions applied in the relevant SQL views.

### 4.4 Customer Repeat Purchase Definition

A repeat customer is defined as a customer with more than one recorded order in the overall customer analysis.

This is a historical repeat-purchase measure within the available dataset, not a prediction of future customer retention.

### 4.5 Monthly Payment Timing

The payment dataset does not contain an actual payment timestamp.

The order purchase timestamp is therefore used as a proxy for monthly payment trend reporting.

This does not represent the exact date on which a payment was processed.

### 4.6 State Volume Segmentation

For the state-level delivery comparison:

- Higher-volume states have at least 886 delivered orders.
- Lower-volume states have fewer than 886 delivered orders.

The comparison uses weighted aggregation for delayed rate and average actual delivery days.

The threshold is an analytical segmentation choice for this project, not an official Olist classification.

### 4.7 Seller Volume Segmentation

For the seller-level delivery comparison:

- Higher-volume sellers have more than 7 delivered orders.
- Lower-volume sellers have 7 or fewer delivered orders.

Seller-level aggregated totals represent seller-order associations. An order involving multiple sellers can contribute to more than one seller's performance data.

These totals should not be interpreted as unique marketplace orders.

---

## 5. SQL and Data Modelling Considerations

### 5.1 Data Grain

Different source tables have different levels of detail:

- Orders: one record per order.
- Order items: one record per order item.
- Payments: one record per payment sequence.
- Reviews: one record per review.
- Products: one record per product.
- Sellers: one record per seller.

Joining these tables without considering their grain can multiply records and distort calculations.

### 5.2 Pre-Aggregation

Where necessary, data is aggregated to the appropriate level before joining.

This is particularly important when combining order-level, item-level and payment-level information.

The analytical views are designed to reduce the risk of duplicated counts and inflated monetary values.

### 5.3 Distinct Counts

Distinct counts are used where the business question concerns unique entities, such as customers, orders, products or sellers.

The choice between `COUNT(*)` and `COUNT(DISTINCT ...)` depends on the grain of the dataset being analysed.

### 5.4 Weighted Aggregation

For grouped delivery comparisons, delayed rates are calculated using total delayed orders divided by total delivered orders.

Average actual delivery days are calculated using order-volume-weighted averages.

This avoids treating states with very different order volumes as equally significant in the combined result.

---

## 6. Tableau Reporting Limitations

### 6.1 Static Historical Reporting

The Tableau dashboards are based on prepared SQL views and exported datasets.

They are designed for historical analysis and are not connected to a continuously updating live operational feed.

### 6.2 Dashboard-Level Filtering

Dashboard interactions are configured selectively based on the analytical purpose of each dashboard.

Not every chart filters every other chart. This is intentional where the underlying data sources have different analytical grains or where independent KPI reporting is preferred.

### 6.3 Metric Definitions

KPI values depend on the definitions, filters and source views used in their calculations.

The same business concept may produce different values when calculated using different eligible populations.

Therefore, KPI comparisons should always consider their underlying definitions and denominators.

---

## 7. Interpretation and Causality

The project identifies historical patterns and relationships within the available data.

However:

- Correlation does not establish causation.
- A higher delayed rate does not independently identify the operational cause.
- A lower repeat-purchase proportion does not establish why customers did not return.
- Sales concentration does not automatically indicate business risk without considering marketplace context.
- Historical performance does not guarantee future results.

Additional operational, financial and customer-level information would be required to validate these interpretations and estimate actual business impact.

---

## 8. Conclusion

The project applies data-quality checks, SQL transformations, appropriate aggregation methods and documented KPI definitions to produce structured business analysis.

Recognising the limitations of the dataset is essential to ensuring that the resulting dashboards and recommendations remain accurate, transparent and useful for decision-making.

These limitations define the boundaries of the current analysis and identify opportunities for future analytical improvement.