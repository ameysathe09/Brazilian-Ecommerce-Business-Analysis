# Brazilian E-Commerce Business Analysis | Olist

## Project Overview

This project analyses the Brazilian E-Commerce Public Dataset by Olist to understand business performance across sales, customers, products, sellers, delivery operations, and payment methods.

The objective is to approach the dataset from a Business Analyst's perspective: identify meaningful business questions, analyse data using SQL, develop relevant KPIs, uncover business insights, and present findings through interactive Tableau dashboards.

The project combines Python-based data exploration, MySQL analysis, and Tableau visualisation to demonstrate an end-to-end business analytics workflow.

## Business Objectives

The key objectives of this project are to:

- Evaluate overall business performance through sales, revenue, and order trends.
- Understand customer purchasing behaviour, repeat purchases, and customer retention patterns.
- Analyse product and category performance to identify sales concentration and opportunities.
- Evaluate seller performance and seller-level business contribution.
- Assess delivery reliability, operational efficiency, and geographical delivery performance.
- Understand payment method contribution and customer payment behaviour.
- Translate analytical findings into practical business recommendations.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Initial data exploration and data upload preparation |
| Pandas & NumPy | Data manipulation and exploration |
| MySQL | Data storage, SQL analysis, KPI calculations, and analytical views |
| DBeaver | SQL development and database management |
| Tableau | Interactive dashboards and business visualisation |
| Excel | Supporting data review and reporting |
| GitHub | Project documentation and portfolio presentation |


## Dataset Source & Attribution

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, made available through Kaggle.

- **Dataset Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Dataset Provider:** Olist
- **Dataset Coverage:** Approximately 100,000 orders from 2016 to 2018.
- **License:** Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International (CC BY-NC-SA 4.0).

The original raw dataset files are not included in this repository. They can be obtained from the original Kaggle source.

Attribution: Olist – Brazilian E-Commerce Public Dataset by Olist, Kaggle.



## Project Workflow

1. **Data Collection:** Used the publicly available Olist Brazilian E-Commerce dataset containing multiple CSV files.
2. **Data Exploration:** Used Python to inspect the dataset, understand its structure, and examine data quality.
3. **Database Preparation:** Uploaded the dataset into MySQL for structured querying and analysis.
4. **Data Quality Assessment:** Examined missing values, duplicate records, relationship integrity, and timestamp inconsistencies.
5. **SQL Analysis:** Developed analytical queries and views to calculate KPIs and answer business questions.
6. **Data Export:** Exported the required SQL views into CSV files for Tableau.
7. **Dashboard Development:** Built six redesigned Tableau dashboards to communicate business performance and analytical findings.
8. **Documentation:** Documented the business context, methodology, findings, recommendations, assumptions, and limitations.

## Tableau Dashboards

The project contains six redesigned dashboards:

| Dashboard | Analytical Focus |
|---|---|
| Executive Overview | Overall business performance and key KPIs |
| Sales & Revenue Analysis | Sales trends, revenue contribution, and order performance |
| Customer Analytics | Customer purchasing behaviour, repeat purchases, and retention |
| Product & Seller Performance | Product, category, and seller-level performance |
| Delivery & Operations Analytics | Delivery reliability, monthly delay trends, fulfilment-stage duration, state-level delivery performance, and seller-level delay comparisons |
| Payments Analytics | Payment method contribution, instalments, and payment trends |

## Key Analytical Findings

Some of the important findings from the analysis include:

- The dataset contains **99,441 orders**, of which **96,478 were delivered**.
- Overall GMV was approximately **R$13.59 million**, while delivered GMV was approximately **R$13.22 million**.
- Approximately **2.03% of customers** placed more than one order in the available dataset.
- Average delivery time for the eligible delivered-order analysis was approximately **12.56 days**.
- The overall delayed delivery rate in the delivery reliability analysis was approximately **6.77%**.
- Credit card payments contributed approximately **78% of the recorded payment value**.
- Product and category analysis highlighted differences in sales contribution, product assortment, and seller participation.
- In the state-level delivery comparison, lower-volume states had a **12.11% delayed rate**, compared with **6.51% for higher-volume states**. Their weighted average actual delivery time was also longer (20.24 days versus 12.19 days).
- In the seller-level delivery comparison, delayed rates were similar across lower-volume and higher-volume sellers (**6.78% and 6.69%, respectively**).

The state comparison groups states using an 886-delivered-order threshold, while the seller comparison uses a 7-delivered-order threshold. Seller-level totals represent seller-order associations rather than unique marketplace orders.

These findings are based on the analytical definitions and eligible populations used in the corresponding SQL analyses. Further details and qualifications are provided in the Business Analysis documentation.

## Project Folder Structure

```text
Brazilian-Ecommerce-Business-Analysis/
│
├── Flat_Files_&_Data_Explore/
│   ├── Brazil_Dataset_SQL_Data_Upload.py
│   └── Brazilian_Dataset_Explore.py
│
├── SQL_Codes/
│   └── SQL scripts organised by analysis section
│
├── Data_Exports/
│   └── CSV exports of SQL views used in Tableau
│
├── Dashboard/
│   ├── Final_Brazil_Olist_Dashboard.twbx
│   └── Screenshots/
│       ├── 01_Executive_Overview.png
│       ├── 02_Sales_Revenue_Analysis.png
│       ├── 03_Customer_Analytics.png
│       ├── 04_Product_Seller_Performance.png
│       ├── 05_Delivery_Operations_Analytics.png
│       └── 06_Payments_Analytics.png
│
├── summaries/
│   └── Data quality report and supporting analysis summaries
│
├── Business_Analysis/
│   ├── 01_Business_Context_and_Objectives.md
│   ├── 02_Business_Questions_and_Decision_Framework.md
│   ├── 03_SQL_Methodology_and_KPI_Definitions.md
│   ├── 04_Data_Analysis_and_Key_Findings.md
│   ├── 05_Business_Recommendations_and_Potential_Impact.md
│   ├── 06_Limitations_and_Assumptions.md
│   └── 07_Project_Conclusion.md
│
├── .gitignore
└── README.md
```

## Detailed Business Analysis Documentation

The `Business_Analysis` folder contains the detailed documentation for this project:

1. **Business Context and Objectives:** Explains the business background, project scope, and objectives.
2. **Business Questions and Decision Framework:** Outlines the questions addressed and the decisions supported by the analysis.
3. **SQL Methodology and KPI Definitions:** Documents the analytical approach, SQL methodology, and KPI calculations.
4. **Data Analysis and Key Findings:** Presents the important findings from the analysis.
5. **Business Recommendations and Potential Impact:** Translates findings into potential business actions and improvements.
6. **Limitations and Assumptions:** Explains data constraints, analytical assumptions, and limitations.
7. **Project Conclusion:** Summarises the overall work, outcomes, and key learnings.

## Important Notes

- This project uses a publicly available historical dataset and does not represent Olist's current business performance.
- Business recommendations are analytical suggestions based on observed patterns; they are not claims of implemented changes or realised financial impact.
- KPI definitions, eligible populations, and aggregation levels may differ across analytical areas. Refer to the detailed documentation for their definitions.
- The dataset has known data quality limitations, which are considered in the analysis and interpretation.

## Conclusion

This project demonstrates an end-to-end Business Analytics workflow, from raw data exploration and database preparation to SQL-based analysis, KPI development, interactive dashboard creation, and business recommendations.

It showcases the application of analytical and visualisation tools to convert raw e-commerce data into structured business insights that can support decision-making.



---

## Dashboard Previews

### 1. Executive Overview
<img src="Dashboard/Screenshots/01_Executive_Overview.png" width="850">

### 2. Sales & Revenue Analysis
<img src="Dashboard/Screenshots/02_Sales_Revenue_Analysis.png" width="850">

### 3. Customer Analytics
<img src="Dashboard/Screenshots/03_Customer_Analytics.png" width="850">

### 4. Product & Seller Performance
<img src="Dashboard/Screenshots/04_Product_Seller_Performance.png" width="850">

### 5. Delivery & Operations Analytics
<img src="Dashboard/Screenshots/05_Delivery_Operations_Analytics.png" width="850">

### 6. Payments Analytics
<img src="Dashboard/Screenshots/06_Payments_Analytics.png" width="850">
