# Olist E-Commerce Dataset – Data Quality Assessment

## 1. Project Overview

This report documents the data profiling and quality assessment performed on the Brazilian E-Commerce Public Dataset by Olist.

The objective of this phase was to evaluate the completeness, consistency, reliability, and integrity of the dataset before proceeding with business analysis and dashboard development.

The assessment was conducted using **Python, MySQL, and DBeaver**.

### Objectives

- Understand the structure and contents of the dataset.
- Identify missing values and duplicate records.
- Validate primary and composite key uniqueness.
- Check referential integrity between related tables.
- Identify invalid values and suspicious date sequences.
- Document data-quality observations and define appropriate preparation actions.

## 2. Dataset Overview

The dataset contains nine relational tables covering orders, customers, products, sellers, payments, reviews, and geolocation information.

| Table | Row Count | Description |
|---|---:|---|
| customers | 99,441 | Customer information |
| orders | 99,441 | Order details and timestamps |
| order_items | 112,650 | Products and sellers associated with orders |
| order_payments | 103,886 | Payment transactions |
| order_reviews | 99,224 | Customer reviews and ratings |
| products | 32,951 | Product attributes |
| sellers | 3,095 | Seller information |
| geolocation | 1,000,163 | ZIP prefix and geographical coordinates |
| category_name_translation | 71 | Portuguese-to-English category mapping |

**Total records across all tables: 1,550,922**

## 3. Profiling Methodology

Initial profiling was performed using Python to understand:

- Row and column counts.
- Column data types.
- Missing-value counts.
- Unique-value counts.
- Common identifiers across tables.

Further validation was performed using SQL.

The SQL assessment covered:

1. Key uniqueness and duplicate detection.
2. Missing and blank values.
3. Referential integrity.
4. Date and timestamp consistency.
5. Numerical value validation.
6. Categorical consistency.
7. Relationship-level checks across tables.

Raw source tables were preserved throughout the profiling process. No records were deleted or modified during this phase.

## 4. Table-Level Data Quality Findings

### 4.1 Orders

**Records:** 99,441

| Check | Finding |
|---|---|
| Order ID uniqueness | All 99,441 order IDs are unique |
| Missing order/customer IDs | None |
| Missing purchase timestamps | None |
| Missing approval timestamps | 160 |
| Missing carrier timestamps | 1,783 |
| Missing customer delivery timestamps | 2,965 |

**Order status distribution**

| Status | Orders |
|---|---:|
| Delivered | 96,478 |
| Shipped | 1,107 |
| Canceled | 625 |
| Unavailable | 609 |
| Invoiced | 314 |
| Processing | 301 |
| Created | 5 |
| Approved | 2 |

**Date sequence validation**

| Validation | Records |
|---|---:|
| Approval before purchase | 0 |
| Carrier handover before approval | 1,359 |
| Customer delivery before carrier handover | 23 |

A total of 1,382 records exhibited at least one of the checked date-sequence violations.

Further investigation showed that 834 of the 1,359 carrier-before-approval violations were associated with two approval dates: 5 July 2018 and 24 April 2018.

**Assessment and preparation decision:**

- Missing timestamps are partly associated with orders that have not progressed through the corresponding fulfilment stage.
- Date-sequence violations are suspicious and require flagging.
- The concentration of anomalies around particular approval dates is worth retaining as an investigation point.
- Preserve original timestamps and avoid modifying records without further evidence.

### 4.2 Order Items

**Records:** 112,650

| Check | Finding |
|---|---|
| Composite key `(order_id, order_item_id)` | All combinations unique |
| Missing key and numerical values | None |
| Negative prices | 0 |
| Zero prices | 0 |
| Negative freight values | 0 |
| Zero freight values | 383 |

**Additional findings**

- 383 items across 339 orders had zero freight charges.
- These records involved 9 sellers and 10 products.
- Four sellers accounted for 369 of the 383 zero-freight items (96.3%).
- Every order had sequential item numbering starting at 1, without gaps.
- All order IDs, product IDs, and seller IDs referenced in this table existed in their respective parent tables.

**Assessment and preparation decision:**

- Zero freight charges may represent legitimate free-shipping arrangements.
- No duplicate composite keys or orphan references were identified.
- Retain zero freight values and investigate their business context during analysis if relevant.

### 4.3 Order Payments

**Records:** 103,886

| Check | Finding |
|---|---|
| Composite key `(order_id, payment_sequential)` | All combinations unique |
| Missing key and payment values | None |
| Negative payment values | 0 |
| Zero payment values | 9 |
| Zero payment installments | 2 |
| Undefined payment type | 3 |

**Additional findings**

- Credit cards accounted for approximately 74% of payment records.
- 2,961 orders had multiple payment records.
- All payment records referenced valid order IDs.
- Payment values were recorded in Brazilian Real (BRL).

**Payment reconciliation**

Payment totals were compared against the sum of merchandise prices and freight charges at the order level.

Using a tolerance of ±0.01:

| Reconciliation outcome | Orders |
|---|---:|
| Matching payment and item totals | 98,362 |
| Payment higher than item totals | 264 |
| Payment lower than item totals | 39 |
| Orders without matching order-item records | 775 |

The 775 orders had payment records but no corresponding order-item records.

Their status distribution was:

| Order Status | Orders |
|---|---:|
| Unavailable | 603 |
| Canceled | 164 |
| Created | 5 |
| Invoiced | 2 |
| Shipped | 1 |

Unavailable and canceled orders accounted for 767 of these 775 records (98.97%).

**Assessment and preparation decision:**

- The 775 records cannot be reconciled against item values because corresponding order-item records are absent.
- This is a relationship-level data-quality observation, not proof of incorrect payments or missing refunds.
- Zero payments, zero installments, and undefined payment types should be retained and flagged for further investigation where relevant.
- Do not assume that payment differences automatically indicate errors; business context may explain some differences.

### 4.4 Order Reviews

**Records:** 99,224

| Check | Finding |
|---|---|
| Composite key `(review_id, order_id)` | All combinations unique |
| Missing key, score, and date fields | None |
| Orders without reviews | 768 |
| Orders with multiple reviews | 547 |
| Multiple-review orders with differing scores | 202 |
| Empty review titles | 2 |
| Empty review messages | 9 |

**Review score distribution**

| Score | Records |
|---|---:|
| 1 | 11,424 |
| 2 | 3,151 |
| 3 | 8,179 |
| 4 | 19,142 |
| 5 | 57,328 |

All review scores were within the expected range of 1–5.

**Date validation**

| Validation | Records |
|---|---:|
| Answer timestamp before review creation timestamp | 0 |
| Review creation before order purchase | 74 |
| Review answer before order purchase | 63 |
| Review creation before actual delivery | 8,320 |
| Review answer before actual delivery, for delivered orders | 4,794 |

The delivery-related checks were performed with the relevant delivery-date and order-status conditions.

**Assessment and preparation decision:**

- Orders without reviews are not necessarily problematic because submitting a review is optional.
- Multiple reviews per order and differing scores should not be resolved by arbitrarily selecting one review.
- Review creation before delivery may reflect the dataset's review-event definitions and should not automatically be treated as an error.
- Purchase-before-review chronology violations and answer-before-delivery records should be flagged for investigation.
- Preserve all original review records and timestamps.

### 4.5 Products

**Records:** 32,951

| Check | Finding |
|---|---|
| Product ID uniqueness | All product IDs unique |
| Missing product category | 610 |
| Missing product name length | 610 |
| Missing product description length | 610 |
| Missing product photo quantity | 610 |
| Missing weight | 2 |
| Missing length | 2 |
| Missing height | 2 |
| Missing width | 2 |
| Blank product categories | 0 |
| Zero or negative populated numerical attributes | 0 |

The 610 records with missing category, name-length, description-length, and photo-quantity attributes were the same product records.

The two products with missing physical dimensions also had missing weight values.

**Category translation validation**

- Both Portuguese and English category columns in the translation table were unique.
- The reverse mapping check also confirmed that English translations were unique across Portuguese categories.
- No many-to-one translation conflicts were identified.
- No unused translation categories were identified.
- The product-to-translation comparison identified category values without corresponding translation records.

**Assessment and preparation decision:**

- Missing product attributes should be retained and handled according to the requirements of each analysis.
- Product categories without translations should be flagged rather than silently discarded.
- Missing physical attributes may affect analyses involving product dimensions or shipping characteristics.

### 4.6 Sellers

**Records:** 3,095

| Check | Finding |
|---|---|
| Seller ID uniqueness | All seller IDs unique |
| Missing seller information | None |
| Blank city/state values | 0 |
| Leading/trailing whitespace | 0 |
| Inconsistent capitalization | None |
| Sellers referenced in order items without matching seller records | 0 |
| Sellers without order items | 0 |

**Assessment and preparation decision:**

No significant structural or referential integrity issues were identified in the seller table.

Seller location attributes can be retained for geographical analysis.

### 4.7 Customers

**Records:** 99,441

| Check | Finding |
|---|---|
| Customer ID uniqueness | All customer IDs unique |
| Unique customer IDs (`customer_unique_id`) | 96,096 |
| Missing customer identifiers | None |
| Blank city/state values | 0 |
| Leading/trailing whitespace | 0 |
| Inconsistent capitalization | None |
| Orders referencing missing customer records | 0 |

**ZIP prefix observations**

| ZIP prefix length | Records |
|---|---:|
| 4 digits | 23,995 |
| 5 digits | 75,446 |

The ZIP prefix column was stored as a numeric type. Consequently, prefixes beginning with zero may have lost their leading zero during data import.

**Assessment and preparation decision:**

- Customer referential integrity was validated successfully.
- `customer_id` identifies the customer record associated with an order, while `customer_unique_id` can be used to identify customers across multiple records.
- Standardise ZIP prefixes as text and investigate leading-zero restoration during preparation.
- Multiple geographical mappings for a ZIP prefix should not automatically be considered invalid.

### 4.8 Geolocation

**Records:** 1,000,163

| Check | Finding |
|---|---|
| Unique ZIP prefixes | 19,015 |
| Four-digit ZIP prefix records | 245,733 |
| Five-digit ZIP prefix records | 754,430 |
| Non-numeric ZIP prefixes | None |
| Latitude outside -90 to +90 | 0 |
| Longitude outside -180 to +180 | 0 |
| Zero latitude/longitude values | 0 |
| ZIP prefixes associated with multiple city/state combinations | 555 |
| Leading/trailing whitespace in city/state | 0 |
| Inconsistent capitalization | None |

**Additional observations**

- The ZIP prefix column was stored as a numeric type.
- Four-digit prefixes may represent five-digit prefixes with a missing leading zero.
- The number of distinct four-digit values remained 4,354 before and after left-padding to five digits.
- Multiple city/state combinations for the same ZIP prefix were observed.

**Assessment and preparation decision:**

- Coordinate range checks passed, although this does not independently verify geographical accuracy.
- ZIP prefixes should be standardised as text during preparation.
- Multiple geographical mappings should be retained for investigation rather than treated as duplicate records.
- The geolocation table contains repeated ZIP prefixes and coordinates; duplicate-looking records should not be deleted without understanding their purpose.

### 4.9 Category Name Translation

**Records:** 71

| Check | Finding |
|---|---|
| Portuguese category names | 71 unique |
| English category names | 71 unique |
| Missing values | None |
| Blank/whitespace-only values | 0 |
| Inconsistent capitalization | None |
| Portuguese categories without translation records | 0 |
| Unused translation categories | 0 |
| Multiple Portuguese categories mapping to one English category | 0 |

**Assessment and preparation decision:**

The translation table is structurally consistent based on the checks performed. Both mapping directions passed the uniqueness checks. It can be used to translate product categories during data preparation.

## 5. Cross-Table Data Quality Findings

The following relationship checks were performed across the dataset.

| Relationship | Result |
|---|---|
| Orders → Customers | 0 missing customer references |
| Order Items → Orders | 0 orphan order references |
| Order Items → Products | 0 orphan product references |
| Order Items → Sellers | 0 orphan seller references |
| Payments → Orders | 0 orphan order references |
| Reviews → Orders | 0 orphan order references |

**Key observations:**

- All tested foreign-key references were valid.
- The 775 payment records without matching order-item records represent a separate relationship-level observation.
- Referential integrity checks were performed in the direction of the referencing table to the referenced table.

## 6. Key Data Quality Observations

The profiling phase identified the following areas requiring attention during data preparation:

| Area | Observation | Planned Treatment |
|---|---|---|
| Order timestamps | 1,382 date-sequence violations | Flag and preserve original timestamps |
| Payment reconciliation | 775 payment orders without order items | Retain separately; investigate before reconciliation |
| Review timestamps | Suspicious chronology records | Preserve and flag |
| Multiple reviews | 547 orders with multiple reviews | Retain all records and define aggregation rules |
| Product attributes | Missing attributes in 610 products and 2 products | Handle according to analytical requirements |
| Product translations | Product category values without translation mappings | Preserve original category and handle unmatched mappings |
| ZIP prefixes | Four-digit prefixes in customer and geolocation tables | Standardise as five-character text where justified |
| Zero freight | 383 order-item records | Retain; investigate business context |
| Payment values | 9 zero-payment and 2 zero-installment records | Retain and investigate where relevant |

## 7. Data Preparation Plan

The next phase will transform the raw dataset into analysis-ready tables while preserving source information.

Planned activities:

1. Standardise ZIP prefixes and relevant text fields.
2. Handle missing product attributes according to analytical requirements.
3. Create consistent date and timestamp fields.
4. Define treatment for suspicious timestamps without overwriting raw values.
5. Join products with category translations.
6. Establish appropriate aggregation levels for orders, order items, payments, and reviews.
7. Create analysis-ready views or tables for business KPIs.
8. Validate row counts and totals after transformations.

**Important:** Raw source tables will remain unchanged. Cleaning, standardisation, and business rules will be applied in the preparation layer.

## 8. Conclusion

The initial profiling and data-quality assessment established a clear understanding of the Olist dataset's structure and identified several areas requiring attention before business analysis.

The key findings include suspicious order and review timestamps, payment records without corresponding order items, missing product attributes, and ZIP prefix standardisation requirements.

At the same time, the major tested key uniqueness and referential integrity checks passed. The category translation table also passed its mapping consistency checks.

These findings will guide the next phase of data preparation and help ensure that subsequent business analysis and dashboards are based on appropriately validated data.

---

## Tools Used

- **Python:** Initial dataset profiling and structural assessment.
- **MySQL:** SQL-based data quality validation and relationship checks.
- **DBeaver:** Database exploration and SQL execution.
- **GitHub:** Project documentation and version control.

*This report documents the profiling results obtained during the assessment. Findings are based on the checks performed and should not be interpreted as proof of the underlying business cause of an anomaly.*