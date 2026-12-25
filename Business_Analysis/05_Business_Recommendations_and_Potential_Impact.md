# Business Recommendations & Potential Impact

## 1. Introduction

This document translates the findings from the Olist E-Commerce Business Intelligence & Analytics Project into potential business recommendations.

The recommendations are based on patterns observed in the SQL analysis and Tableau dashboards.

They are intended to demonstrate how data-driven insights can support business decisions. The recommendations have not been implemented or tested against actual operational changes, so the potential impact is described qualitatively rather than as guaranteed financial improvement.

---

## 2. Delivery & Operational Efficiency

### Recommendation 1: Investigate the Carrier-to-Customer Delivery Stage

**Supporting finding:**

The operational efficiency analysis reports the following average fulfilment-stage durations:

- Purchase to Approval: 0.434 days
- Approval to Carrier: 2.859 days
- Carrier to Customer: 9.334 days

The carrier-to-customer stage accounts for the longest average duration.

**Recommended action:**

Investigate the carrier-to-customer stage to identify potential opportunities to improve delivery efficiency. Further analysis could examine transportation routes, regional logistics performance, carrier performance and estimated delivery accuracy.

**Potential business impact:**

- Better visibility into transportation delays.
- Opportunities to improve delivery predictability.
- Improved ability to identify operational bottlenecks.
- Potential improvement in customer delivery experience.

### Recommendation 2: Prioritise Investigation of Lower-Volume States

**Supporting finding:**

The state-level volume comparison identifies:

| Metric | Higher-Volume States | Lower-Volume States |
|---|---:|---:|
| Delayed Rate | 6.51% | 12.11% |
| Average Actual Delivery Days | 12.19 days | 20.24 days |

Lower-volume states show a higher delayed rate and longer average actual delivery times.

**Recommended action:**

Prioritise further investigation of lower-volume states to understand whether regional logistics coverage, transportation routes, carrier availability or other operational factors contribute to weaker delivery performance.

The comparison should be supplemented with state-level and route-level analysis before operational decisions are made.

**Potential business impact:**

- Earlier identification of regions with weaker delivery performance.
- Better prioritisation of logistics investigations.
- Improved regional performance monitoring.
- Opportunities to improve delivery reliability in underserved regions.

### Recommendation 3: Monitor Seller Delivery Performance

**Supporting finding:**

The seller-volume comparison reports:

| Metric | Lower-Volume Sellers | Higher-Volume Sellers |
|---|---:|---:|
| Delayed Rate | 6.78% | 6.69% |
| Average Actual Delivery Days | 11.96 days | 12.54 days |

The delayed rates are similar across the two seller-volume groups.

**Recommended action:**

Avoid using seller order volume alone as an indicator of delivery reliability. Instead, monitor individual seller performance using delayed rate, actual delivery duration and order volume together.

Investigate individual sellers with consistently weaker delivery outcomes rather than assuming that lower-volume sellers necessarily perform worse.

**Potential business impact:**

- More balanced seller performance monitoring.
- Better identification of individual seller-level issues.
- More informed seller support and operational reviews.
- Reduced risk of making decisions based solely on seller size.

---

## 3. Customer Retention and Experience

### Recommendation 4: Investigate Opportunities to Improve Repeat Purchasing

**Supporting finding:**

The customer analysis identifies:

- 96,096 unique customers.
- 1,950 repeat customers.
- An overall repeat-customer proportion of approximately 2.03%.

The cohort analysis provides an additional view of customer activity over time.

**Recommended action:**

Investigate customer retention patterns and identify when customers are most likely to stop purchasing.

Potential initiatives could include targeted retention campaigns, personalised product recommendations and customer re-engagement programmes.

These initiatives should be tested using controlled experiments before being rolled out broadly.

**Potential business impact:**

- Improved understanding of customer retention.
- Better targeting of customer engagement initiatives.
- Opportunities to increase repeat purchasing.
- Greater long-term customer value.

### Recommendation 5: Monitor Delivery Experience Alongside Customer Reviews

**Supporting finding:**

The analysis reports an average review score of approximately 4.09 out of 5, alongside delivery reliability and delay metrics.

**Recommended action:**

Monitor delivery performance and review scores together to investigate whether delayed deliveries are associated with weaker customer feedback.

Further analysis should compare review distributions across on-time and delayed orders while accounting for other possible influences.

**Potential business impact:**

- Better understanding of factors associated with customer feedback.
- Earlier identification of customer experience issues.
- Improved prioritisation of delivery-related service improvements.

---

## 4. Product and Marketplace Performance

### Recommendation 6: Review Product and Category Contribution

**Supporting finding:**

The product and category analysis evaluates GMV, units sold, product count, seller count and average selling price.

The analysis also identifies R$179,535.28 in GMV under the Uncategorized group.

**Recommended action:**

Review product-category mapping to improve the completeness of category reporting.

Use category-level sales contribution, units sold and average selling price together when evaluating product assortment and commercial opportunities.

**Potential business impact:**

- More reliable category-level reporting.
- Better visibility into product assortment performance.
- Improved identification of commercially important categories.
- More informed product and category planning.

### Recommendation 7: Monitor Product and Seller Concentration

**Supporting finding:**

The product and seller dashboard examines sales distribution and concentration across products and sellers.

**Recommended action:**

Monitor the contribution of leading products and sellers to overall merchandise sales.

Investigate categories or sales segments that depend heavily on a small number of products or sellers.

**Potential business impact:**

- Better visibility into marketplace dependency.
- Improved awareness of concentration risk.
- More informed assortment and seller diversification decisions.

---

## 5. Payment Analysis

### Recommendation 8: Monitor Payment Method and Instalment Behaviour

**Supporting finding:**

Credit cards account for approximately 78% of analysed payment value, while boleto contributes approximately 18%.

The analysis also identifies 2,961 orders with multiple payment records, including 2,246 orders using more than one distinct payment method.

**Recommended action:**

Monitor payment method contribution, instalment behaviour and multiple-payment patterns over time.

Further investigation could examine whether payment preferences differ across customer segments, order values or product categories.

**Potential business impact:**

- Better understanding of payment preferences.
- Improved payment-method reporting.
- More informed evaluation of payment options.
- Better visibility into complex payment behaviour.

---

## 6. Prioritisation of Recommendations

The following table summarises the recommended areas of investigation.

| Priority | Area | Recommended Focus |
|---|---|---|
| High | Delivery Operations | Investigate carrier-to-customer delivery duration |
| High | Regional Performance | Investigate lower-volume states with weaker delivery performance |
| High | Customer Retention | Understand repeat-purchase and cohort behaviour |
| Medium | Seller Performance | Monitor individual seller delivery reliability |
| Medium | Customer Experience | Examine delivery performance alongside review scores |
| Medium | Product & Category | Improve category mapping and monitor contribution |
| Medium | Marketplace Concentration | Monitor dependency on leading products and sellers |
| Medium | Payments | Monitor payment method and instalment behaviour |

Priorities are indicative and based on the observed findings and potential business relevance. They are not the result of a quantified cost-benefit assessment.

---

## 7. Expected Overall Business Value

If investigated, validated and implemented appropriately, these recommendations could support:

1. **Operational efficiency:** Better identification of delivery bottlenecks and regional performance issues.

2. **Customer retention:** Improved understanding of repeat-purchase behaviour and opportunities for customer engagement.

3. **Marketplace performance:** Better visibility into product, category and seller contribution.

4. **Payment insights:** Improved understanding of payment-method distribution and instalment behaviour.

5. **Data-driven decision-making:** More consistent use of clearly defined KPIs and analytical reporting across business functions.

---

## 8. Conclusion

The purpose of this analysis is not simply to report historical performance but to identify areas where further investigation and business action may be valuable.

By connecting SQL analysis, KPI definitions and interactive Tableau dashboards with practical recommendations, the project demonstrates how business analytics can support operational monitoring, customer understanding and commercial decision-making.

All recommendations should be validated using additional data and, where appropriate, controlled implementation before their actual business impact is measured.