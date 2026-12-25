# Data Analysis & Key Findings

## 1. Overview

This document summarises the key findings from the six analytical areas developed in the Olist E-Commerce Business Intelligence & Analytics Project.

The analysis uses SQL-prepared datasets and Tableau dashboards to examine commercial performance, customer behaviour, product and seller contribution, delivery operations and payment patterns.

The findings are based on the historical records available in the Olist Brazilian E-Commerce Public Dataset.

The document distinguishes between:
- **Observed findings:** Patterns and numerical results identified in the dataset.
- **Business interpretation:** What those observations may indicate.
- **Areas for further investigation:** Questions that require additional data or validation.

---

## 2. Executive Overview

### 2.1 Overall Dataset Performance

The dataset contains 99,441 orders.

The recorded order-status distribution includes:

| Order Status | Orders |
|---|---:|
| Delivered | 96,478 |
| Shipped | 1,107 |
| Canceled | 625 |
| Unavailable | 609 |
| Invoiced | 314 |
| Processing | 301 |
| Created | 5 |
| Approved | 2 |

Delivered orders account for the large majority of recorded orders.

### 2.2 GMV

| Metric | Value |
|---|---:|
| Overall GMV | R$13,591,643.70 |
| Delivered GMV | R$13,221,498.11 |

Overall GMV represents merchandise value across all order statuses, whereas delivered GMV includes merchandise value associated with delivered orders.

These metrics are kept separate because they answer different business questions.

### 2.3 Business Interpretation

The marketplace has a high proportion of orders recorded as delivered. However, overall GMV and delivered GMV should be monitored separately to distinguish total recorded merchandise value from merchandise value associated with successfully delivered orders.

The Executive Overview provides a consolidated starting point for investigating the more detailed commercial and operational areas.

---

## 3. Sales & Revenue Analysis

### 3.1 Analytical Focus

The Sales & Revenue Analysis examines merchandise sales at order-item level and provides insight into:

- Sales and GMV trends over time.
- Revenue contribution across product categories.
- Average order value and sales performance.
- Changes in commercial performance across reporting periods.

### 3.2 Key Findings

The overall merchandise GMV recorded in the dataset is R$13,591,643.70.

Delivered merchandise GMV is R$13,221,498.11.

The difference between these figures highlights why order status matters when interpreting sales performance.

The analysis uses purchase date as the basis for monthly sales reporting. This provides a consistent time reference for analysing when orders were placed.

### 3.3 Business Interpretation

Monthly GMV trends help identify periods of stronger and weaker commercial activity.

Category-level contribution helps stakeholders understand which product groups account for a larger share of merchandise sales.

Average order value provides an additional perspective beyond total GMV because it relates merchandise value to order volume.

**Further investigation:** Changes in monthly sales should be examined alongside order volume and average order value to understand whether changes are driven by more orders, higher order values or both.

---

## 4. Customer Analytics

### 4.1 Customer Base

The dataset contains:

- 96,096 unique customers across the overall customer analysis.
- 94,990 unique customers in the eligible delivered-order population.

The difference reflects the use of different order populations for different customer metrics.

### 4.2 Repeat Purchase Behaviour

The overall customer analysis identified:

| Metric | Value |
|---|---:|
| Unique Customers | 96,096 |
| Repeat Customers | 1,950 |
| Maximum Orders by a Customer | 16 |

The overall repeat-customer proportion is approximately 2.03%.

This metric is based on customers with more than one recorded order in the overall customer population.

For purchase-frequency and cohort analysis, canceled and unavailable orders are excluded.

### 4.3 Delivery Experience

Within the eligible delivered-order customer analysis:

| Metric | Value |
|---|---:|
| Eligible Delivered Orders | 96,470 |
| On-Time Orders | 88,644 |
| Late Orders | 7,826 |
| Average Delivery Duration | 12.56 days |

These figures describe the eligible delivered-order population used in the customer analysis.

### 4.4 Customer Reviews

The average review score in the customer analysis is approximately 4.09 out of 5.

This provides a broad view of customer feedback, but an average score alone does not explain why customers gave particular ratings.

### 4.5 Business Interpretation

The overall repeat-customer proportion is relatively low compared with the size of the recorded customer base. This makes repeat purchasing an important area for further investigation.

Cohort analysis provides a more meaningful way to examine customer activity over time because customers enter the dataset in different months and have different observation periods.

Delivery experience and review patterns should also be examined together. However, an observed relationship between delivery experience and review scores does not by itself establish causation.

---

## 5. Product & Seller Performance

### 5.1 Analytical Coverage

The analysis covers:

| Dataset | Records |
|---|---:|
| Product Performance | 32,951 products |
| Category Performance | 74 categories |
| Seller Performance | 3,095 sellers |

The analysis evaluates product sales, category contribution, seller performance, average selling price and concentration patterns.

### 5.2 Category-Level Findings

The category analysis identifies an `Uncategorized` group with GMV of R$179,535.28.

This reflects products for which a usable translated category was not available in the category analysis.

The category dashboard compares categories using several dimensions:

- Units sold.
- Product count.
- Seller count.
- Average selling price.

Using multiple dimensions helps avoid interpreting category performance solely through revenue.

### 5.3 Product and Seller Concentration

The dashboard also examines product and seller concentration.

The purpose is to understand whether merchandise sales are distributed broadly or depend more heavily on a smaller group of products or sellers.

Historical seller-count analysis provides another perspective by examining category GMV in relation to the number of sellers associated with the category.

### 5.4 Business Interpretation

High sales concentration may indicate dependency on a limited number of products or sellers.

Categories with a high product or seller count do not necessarily generate the highest sales. Comparing these measures helps identify differences between assortment size, marketplace participation and commercial contribution.

The results can support further investigation into product assortment, seller dependency and category-level opportunities.

---

## 6. Delivery & Operations Analytics

### 6.1 Delivery Reliability

The Delivery & Operations dashboard reports an overall delayed delivery rate of approximately 6.77% for its displayed analysis.

The dashboard also examines delivery trends over time and compares actual delivery dates with estimated delivery dates.

The customer analysis uses a separate eligible-order population and reports 88,644 on-time orders and 7,826 late orders out of 96,470 eligible delivered orders.

These figures should not be mixed without checking the underlying view and denominator, as the dashboard metrics can use different eligibility conditions.

### 6.2 Monthly Delivery Trends

The monthly delivery analysis identifies a delayed delivery rate reaching approximately 18.96% in January 2017, with 750 orders in that reporting period.

This highlights the importance of monitoring delivery performance over time rather than relying only on an overall average.

### 6.3 Delay Severity

The delay-severity analysis reports:

| Severity | Orders |
|---|---:|
| Minor | 4,235 |
| Moderate | 1,954 |
| Severe | 345 |

The severity grouping provides additional context beyond a simple on-time versus delayed classification.

### 6.4 Fulfilment Stage Duration

The operational efficiency analysis reports the following average stage durations:

| Fulfilment Stage | Average Duration |
|---|---:|
| Purchase to Approval | 0.434 days |
| Approval to Carrier | 2.859 days |
| Carrier to Customer | 9.334 days |

The carrier-to-customer stage has the longest average duration among the three stages.

### 6.5 Geographical Delivery Performance

The geographical delivery analysis evaluates delivery reliability across customer states and examines whether delivery performance differs between higher-volume and lower-volume states.

The state-level analysis covers **41 states** and is presented in the Tableau dashboard through the **State-wise Delivery Delay Rate** map.

A supporting SQL analysis further groups states based on their total delivered-order volume:

- **Higher-Volume States:** 886 or more delivered orders per state.
- **Lower-Volume States:** Fewer than 886 delivered orders per state.

The aggregated comparison is:

| Metric | Higher-Volume States | Lower-Volume States |
|---|---:|---:|
| Delivered Orders | 92,003 | 4,467 |
| Delayed Orders | 5,993 | 541 |
| Delayed Rate | 6.51% | 12.11% |
| Average Actual Delivery Days | 12.19 days | 20.24 days |

The delayed rate is calculated using the combined delayed orders divided by combined delivered orders within each volume group. Average actual delivery days is calculated as a weighted average, using each state's delivered-order volume as its weight.

The analysis indicates that lower-volume states have a higher delayed rate and longer average actual delivery times than higher-volume states.

The Tableau dashboard includes a **State Volume vs Delivery Performance** chart to compare delayed rates across the two volume groups. Total delivered orders are displayed as labels, while weighted average actual delivery days can be viewed through the tooltip.

**Business interpretation:** Delivery performance should not be evaluated using order volume alone. Lower-volume states may also require operational investigation because their observed delivery performance is weaker. However, this comparison identifies an association and does not establish that lower order volume causes delivery delays.

### 6.6 Seller Volume and Delivery Performance

The seller-level analysis evaluates whether sellers handling different order volumes experience different delivery outcomes.

Sellers are grouped based on their total delivered orders:

- **Higher-Volume Sellers:** More than 7 delivered orders.
- **Lower-Volume Sellers:** 7 or fewer delivered orders.

The supporting SQL analysis produces the following comparison:

| Metric | Lower-Volume Sellers | Higher-Volume Sellers |
|---|---:|---:|
| Seller-Order Associations | 4,454 | 93,357 |
| Delayed Seller-Order Associations | 302 | 6,245 |
| Delayed Rate | 6.78% | 6.69% |
| Average Actual Delivery Days | 11.96 days | 12.54 days |

The delayed rate is calculated as the total delayed seller-order associations divided by total seller-order associations within each volume group.

**Important methodological note:** These totals represent seller-order associations, not unique orders. An order involving multiple sellers can be counted once for each associated seller. Therefore, the totals should not be interpreted as unique order counts across the two seller groups.

The Tableau dashboard presents this comparison through the **Seller Volume vs Delay Rate** chart.

**Business interpretation:** The delayed rates are very similar across the two seller-volume groups (6.78% versus 6.69%). In this analysis, seller order volume alone does not show a meaningful difference in delayed delivery rates. Further seller-level investigation would be needed to identify specific operational issues.

### 6.7 Business Interpretation

The delivery analysis highlights three areas worth further investigation:

Fulfilment efficiency: The carrier-to-customer stage has the longest average duration at 9.334 days, making it an important stage to examine when investigating delivery delays.

Regional delivery performance: Lower-volume states show a higher delayed rate (12.11%) and longer average actual delivery times (20.24 days) than higher-volume states. This suggests that regional delivery performance should be monitored independently of order volume.

Seller delivery performance: Delayed rates are similar across higher-volume and lower-volume sellers (6.69% and 6.78%, respectively). Seller order volume alone does not explain a meaningful difference in delayed delivery rates in this analysis.

Together, these findings demonstrate the importance of examining delivery performance at multiple levels: fulfilment stage, geographical region and seller.

These observations identify areas for further operational investigation but do not independently establish the causes of delivery delays.

---

## 7. Payments Analytics

### 7.1 Payment Method Distribution

The payment analysis reports the following payment-method contribution:

| Payment Method | Payment Records | Distinct Orders | Payment Value |
|---|---:|---:|---:|
| Credit Card | 76,795 | 76,505 | R$12,542,084.19 |
| Boleto | 19,784 | Not recorded here | R$2,869,361.27 |
| Voucher | 5,775 | 3,866 | R$379,436.87 |
| Debit Card | 1,529 | 1,528 | R$217,989.79 |
| Not Defined | 3 | Not recorded here | Not recorded here |

Credit cards account for approximately 78% of total payment value, while boleto accounts for approximately 18%.

The remaining payment methods contribute smaller shares.

Payment record counts and distinct order counts are different measures because one order can have multiple payment records.

### 7.2 Multiple Payment Records

The order-level payment analysis identifies:

- 2,961 orders with multiple payment records.
- 2,246 orders using more than one distinct payment method.
- Payment sequence values ranging from 1 to 29.

These figures demonstrate why payment records must not be treated as equivalent to orders.

An order with multiple payment records does not necessarily use multiple distinct payment methods.

### 7.3 Instalment Analysis

The instalment analysis examines payment records by payment method and instalment count.

It separates `payment_sequential` from `payment_installments`:

- `payment_sequential` identifies the sequence of payment records within an order.
- `payment_installments` represents the instalment count associated with a payment record.

This distinction is necessary for interpreting payment behaviour correctly.

### 7.4 Monthly Payment Trends

Monthly payment trends use the order purchase timestamp as a proxy for payment activity because the payment table does not contain an actual payment timestamp.

This provides a consistent monthly reporting reference, but it should not be interpreted as the exact date on which payment was processed.

### 7.5 Business Interpretation

Credit cards represent the largest payment method by both record count and payment value in the analysed data.

The multiple-payment analysis also shows that payment behaviour cannot be understood by looking only at payment method totals.

Payment value should not be treated as interchangeable with GMV because the two measures are calculated from different source data and may include different components.

---

## 8. Cross-Dashboard Observations

The six dashboards provide complementary views of marketplace performance.

Several broader observations emerge:

1. **Commercial performance:** Overall and delivered GMV provide different perspectives on merchandise value and order fulfilment status.

2. **Customer behaviour:** The overall repeat-customer proportion is low, making customer retention and cohort activity important areas for further analysis.

3. **Product and seller contribution:** Product, category and seller concentration should be considered alongside sales volume and GMV.

4. **Delivery performance:** The longest average fulfilment stage is carrier to customer, while regional comparisons show differences in delivery reliability.

5. **Payment behaviour:** Credit cards contribute the largest share of payment value, while multiple payment records require order-level analysis.

6. **Data quality:** Missing attributes, timestamp anomalies and unmatched records must be considered when interpreting analytical results.

---

## 9. Important Interpretation Considerations

The following distinctions are important when using the findings:

- Overall GMV and delivered GMV are different measures.
- Customer purchase-frequency and cohort analysis excludes canceled and unavailable orders.
- Delivery metrics depend on the eligibility conditions of the underlying view.
- Payment records are not equivalent to distinct orders.
- Payment value is not interchangeable with merchandise GMV.
- Purchase month is used as a proxy for payment timing.
- A correlation or observed pattern does not establish causation.
- Recommendations based on these findings require further validation before implementation.

---

## 10. Conclusion

The analysis provides a structured view of the Olist marketplace across commercial, customer, product, seller, delivery and payment dimensions.

The dashboards translate prepared SQL datasets into business-focused reporting tools, helping users monitor performance, identify patterns and investigate areas that may require attention.

The most important outcome is not any single KPI, but the ability to connect multiple business areas and interpret their results using clearly defined metrics, appropriate data grain and documented assumptions.

The findings form the basis for the business recommendations presented in the next document.