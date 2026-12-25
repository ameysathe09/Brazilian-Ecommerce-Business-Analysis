# Project Conclusion

## 1. Project Summary

The Olist E-Commerce Business Intelligence & Analytics Project was developed to analyse the Brazilian E-Commerce Public Dataset and demonstrate how transactional data can be transformed into meaningful business insights.

The project covers six major analytical areas:

1. Executive Overview
2. Sales & Revenue Analysis
3. Customer Analytics
4. Product & Seller Performance
5. Delivery & Operations Analytics
6. Payments Analytics

The objective was to build a structured analytical solution that connects business questions, SQL-based data preparation, KPI definitions and interactive Tableau dashboards.

---

## 2. Analytical Approach

The project followed a structured business analytics workflow:

### Step 1: Data Understanding and Quality Assessment

The source datasets were explored to understand their structure, relationships, record counts and data-quality issues.

Data-quality checks were performed to identify missing attributes, timestamp inconsistencies, duplicate-related considerations and unmatched records.

### Step 2: SQL-Based Data Preparation

MySQL was used to prepare analytical datasets and views.

The SQL work included:

- Joining related datasets using appropriate keys.
- Aggregating data to the required analytical grain.
- Creating business-focused metrics and KPIs.
- Analysing sales, customers, products, sellers, delivery and payments.
- Applying eligibility conditions to ensure meaningful calculations.
- Using weighted aggregation where appropriate.

### Step 3: Business Analysis

The prepared datasets were used to investigate business questions relating to marketplace performance.

The analysis examined commercial contribution, customer purchasing behaviour, product and seller performance, delivery reliability, fulfilment efficiency and payment patterns.

### Step 4: Tableau Dashboard Development

Tableau was used to convert the prepared analytical datasets into six interactive dashboards.

The dashboards provide consolidated KPI reporting, trend analysis, category and seller comparisons, geographical delivery analysis and payment-method reporting.

Dashboard interactions were configured to support relevant analysis while preserving KPI consistency where required.

### Step 5: Findings and Recommendations

The analytical findings were interpreted from a business perspective.

Potential recommendations were developed around delivery operations, regional performance, customer retention, product and seller monitoring, and payment behaviour.

These recommendations represent opportunities for further investigation rather than implemented business changes.

---

## 3. Key Project Outcomes

The project demonstrates the ability to:

- Translate broad business requirements into measurable analytical questions.
- Understand relational datasets and their different levels of detail.
- Use SQL to prepare and analyse data for reporting.
- Define KPIs with clear business meanings and appropriate denominators.
- Identify and address data-quality considerations.
- Analyse trends, distributions, segments and performance differences.
- Apply weighted averages and appropriate aggregation techniques.
- Build business-focused Tableau dashboards.
- Interpret analytical findings and translate them into potential business recommendations.
- Document assumptions, limitations and methodology.

---

## 4. Overall Business Insights

The analysis highlights several areas of business interest:

- **Marketplace performance:** Overall GMV and delivered GMV provide complementary views of merchandise value.
- **Customer behaviour:** Repeat purchasing and cohort activity provide opportunities to investigate customer retention.
- **Product and seller performance:** Category contribution and sales concentration help explain how merchandise value is distributed.
- **Delivery operations:** The carrier-to-customer stage has the longest average fulfilment duration.
- **Regional performance:** Lower-volume states show a higher delayed rate than higher-volume states in the supporting SQL comparison.
- **Seller performance:** Delayed rates are similar across the higher-volume and lower-volume seller groups.
- **Payments:** Credit cards contribute the largest share of analysed payment value, while multiple payment records require careful order-level analysis.

These findings demonstrate why marketplace performance should be examined across multiple business dimensions rather than through isolated KPIs.

---

## 5. Business Value

The project demonstrates how structured business analytics can support:

- Performance monitoring through clearly defined KPIs.
- Identification of operational areas requiring further investigation.
- Better understanding of customer purchasing behaviour.
- Evaluation of product, category and seller contribution.
- More informed regional delivery performance monitoring.
- Consistent reporting across commercial and operational functions.

The actual financial or operational impact of these recommendations would need to be measured through further investigation and implementation.

---

## 6. Project Limitations and Future Scope

The analysis is based on historical public data and does not represent Olist's current operational performance.

Potential future improvements include:

- More detailed customer retention and lifetime-value analysis.
- Profitability analysis using cost and commission information.
- Deeper seller-level and logistics-provider performance analysis.
- More detailed regional and route-level delivery analysis.
- Predictive modelling for delivery delays and customer repeat purchasing.
- Automated data refresh and reporting workflows.
- Further validation of business recommendations using additional operational data.

These improvements would extend the current descriptive and diagnostic analysis into more advanced analytical applications.

---

## 7. Final Conclusion

This project demonstrates an end-to-end Business Analytics workflow, beginning with raw e-commerce data and progressing through data-quality assessment, SQL-based analysis, KPI development, Tableau visualisation and business recommendations.

The primary outcome is a structured reporting solution that makes historical marketplace performance easier to understand and investigate.

More importantly, the project demonstrates the ability to approach data from a business perspective: identifying the right questions, selecting appropriate metrics, understanding data limitations and communicating findings in a way that can support decision-making.

The project serves as a practical demonstration of SQL, data analysis, business understanding, analytical reasoning and dashboard development.