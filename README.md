# ClassicModels B2B Sales & Customer Analytics


An end-to-end data analytics case study analyzing a historical B2B enterprise database (`classicmodels`). This project translates raw ERP data into strategic business insights covering product performance, customer segmentation, churn risk, revenue concentration, and sales rep efficiency.


## 📋 Table of Contents
1. [Project Overview & Schema Architecture](#project-overview--schema-architecture)
2. [Executive Summary & Key Takeaways](#executive-summary--key-takeaways)
3. [Core Analyses & SQL Workflows](#core-analyses--sql-workflows)
   - [1. Pareto / ABC Product & Customer Analysis](#1-pareto--abc-product--customer-analysis)
   - [2. RFM Customer Segmentation](#2-rfm-customer-segmentation)
   - [3. Churn & Inactivity Audit](#3-churn--inactivity-audit)
   - [4. Tiered Customer Lifetime Value (LTV)](#4-tiered-customer-lifetime-value-ltv)
   - [5. Time-Series & MoM Revenue Growth](#5-time-series--mom-revenue-growth)
   - [6. Sales Rep Performance Attribution](#6-sales-rep-performance-attribution)
4. [Repository Directory Structure](#repository-directory-structure)

## 🏢 Project Overview & Schema Architecture
**ClassicModels** is a scale-model car and vehicle distributor operating globally. The underlying relational database tracks internal supply chain operations across 7 core tables:
* `customers`: Account details and assigned sales representatives.
* `orders`: Historical order headers and transactional dates.
* `orderdetails`: Line-item quantities, product codes, and pricing.
* `payments`: Historical cash inflows tied to customer accounts.
* `products`: Inventory catalog, product lines, and MSRP.
* `employees`: Sales staff and organizational hierarchy.
* `productlines`: Categorical groupings for inventory.


### Questions this analysis answer

- How concentrated are customer payments across ABC value tiers?
- Which customer segments emerge from recency, order frequency, and spend?
- How many ordering customers are active versus inactive for more than 180 days?
- How do customers distribute across payment-based lifetime-value tiers?
- How does monthly payment revenue change compared with the previous month?
- How much payment revenue is attributed to each sales representative?

## Queries

| File | Analysis |
| --- | --- |
| `sql/01_pareto_abc_analysis.sql` | ABC tiers by customer payment value |
| `sql/02_rfm_segmentation.sql` | Customer RFM scores and segments |
| `sql/03_churn_inactivity_audit.sql` | Active versus inactive customer counts |
| `sql/04_tiered_customer_ltv.sql` | Payment-based customer LTV tiers |
| `sql/05_mom_revenue_growth.sql` | Month-over-month payment revenue growth |
| `sql/06_sales_rep_performance.sql` | Payment revenue attributed to sales representatives |

## 🛠️ Core Analyses & SQL Workflows

### 1. Pareto / ABC Product & Customer Analysis
* **Business Question:** Which products and customers generate the top 80% of total revenue?
* **SQL Script:** [`sql/01_pareto_abc_analysis.sql`](sql/01_pareto_abc_analysis.sql)
* **Key Finding:** Top-performing product lines dictate inventory priority, ensuring warehouse capital isn't tied up in slow-moving stock.

### 2. RFM Customer Segmentation
* **Business Question:** How can we segment customers based on Recency, Frequency, and Monetary value to identify champions versus at-risk accounts?
* **SQL Script:** [`sql/02_rfm_segmentation.sql`](sql/02_rfm_segmentation.sql)
* **Key Finding:** Provides marketing and sales teams with clear behavioral buckets for automated email and outreach campaigns.

### 3. Churn & Inactivity Audit
* **Business Question:** Using the last recorded order date (`2005-05-31`) as our analytical anchor, how many customers have been inactive for over 180 days?
* **SQL Script:** [`sql/03_churn_inactivity_audit.sql`](sql/03_churn_inactivity_audit.sql)
* **Output Preview:**

| Customer status | Customer count |
| --- | ---: |
| Churned/Inactive | 51 |
| Active | 47 |

[View the full churn CSV](./outputs/churn%20summary.csv).

### 4. Tiered Customer Lifetime Value (LTV)
* **Business Question:** What is the cumulative lifetime value of each customer, and how do they tier into Platinum, Gold, and Standard categories?
* **SQL Script:** [`sql/04_tiered_customer_ltv.sql`](sql/04_tiered_customer_ltv.sql)
* **Output Preview (Top 5 Accounts):**

| Customer name | Total LTV | Payments made | Average payment | LTV tier |
| :--- | ---: | ---: | ---: | :--- |
| Euro+ Shopping Channel | $715,738.98 | 13 | $55,056.84 | Platinum (High Value) |
| Mini Gifts Distributors Ltd. | $584,188.24 | 9 | $64,909.80 | Platinum (High Value) |
| Australian Collectors, Co. | $180,585.07 | 4 | $45,146.27 | Platinum (High Value) |
| Muscle Machine Inc | $177,913.95 | 4 | $44,478.49 | Platinum (High Value) |
| Dragon Souveniers, Ltd. | $156,251.03 | 4 | $39,062.76 | Platinum (High Value) |

*View the complete 98-customer breakdown in [`outputs/ltv_customer_tiers.csv`](outputs/ltv_customer_tiers.csv).*

### 5. Time-Series & MoM Revenue Growth
* **Business Question:** How does monthly revenue fluctuate over time, and what is the month-over-month (MoM) growth percentage using window functions (`LAG()`)?
* **SQL Script:** [`sql/05_mom_revenue_growth.sql`](sql/05_mom_revenue_growth.sql)
* **Key Finding:** Highlights seasonal sales spikes and contraction periods across historical calendar years.

### 6. Sales Rep Performance Attribution
* **Business Question:** Which sales representatives are driving the highest revenue relative to the number of client accounts they manage?
* **SQL Script:** [`sql/06_sales_rep_performance.sql`](sql/06_sales_rep_performance.sql)
* **Output Preview (Top 5 Reps):**

| Employee # | Sales representative | Customers managed | Attributed revenue | Average payment |
| ---: | :--- | ---: | ---: | ---: |
| 1370 | Gerard Hernandez | 7 | $1,112,003.81 | $38,344.96 |
| 1165 | Leslie Jennings | 6 | $989,906.55 | $47,138.41 |
| 1401 | Pamela Castillo | 10 | $750,201.87 | $27,785.25 |
| 1501 | Larry Bott | 8 | $686,653.25 | $32,697.77 |
| 1504 | Barry Jones | 9 | $637,672.65 | $30,365.36 |

[View the full sales-rep attribution CSV](./outputs/sales_rep_attribution.csv).

## 💡 Executive Summary & Key Takeaways
* **Revenue Concentration (Pareto Principle):** A small fraction of products and accounts drive the lion's share of revenue, aligning closely with standard wholesale B2B distribution models.
* **Retention Vulnerability:** Over **50% of the historical customer base** (>180 days inactive relative to the dataset anchor date of May 31, 2005) is currently classified as churned or inactive, signaling an urgent need for targeted win-back campaigns.
* **High-Value Account Split:** Top-tier "Platinum" accounts fall into two distinct behavioral buckets: *High-Frequency Whales* (frequent recurring orders) and *Big-Ticket Occasional Buyers* (rare, massive orders).

### Recommendations to evaluate once results are available

- Prioritize retention outreach for high-value customers classified as at-risk
  or inactive.
- Review the 51 inactive customers and prioritize outreach using customer
  value and account context.
- Review monthly revenue changes alongside customer mix before attributing
  growth or declines to a specific cause.
- Compare sales-representative revenue with managed-customer counts and other
  account context before interpreting performance differences.


## Project structure

```text
repository root/
|-- .gitignore
|-- README.md
|-- sql/
|   |-- 01_pareto_abc_analysis.sql
|   |-- 02_rfm_segmentation.sql
|   |-- 03_churn_inactivity_audit.sql
|   |-- 04_tiered_customer_ltv.sql
|   |-- 05_mom_revenue_growth.sql
|   `-- 06_sales_rep_performance.sql
|-- outputs/
|   |-- churn summary.csv
|   |-- ltv_customer_tiers.csv
|   `-- sales_rep_attribution.csv
`-- assets/
    `-- .gitkeep
```

The output tables are previews in this README; `outputs/` contains only the
CSV exports. 
