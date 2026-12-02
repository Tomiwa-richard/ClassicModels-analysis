# ClassicModels B2B Sales & Customer Analytics

## Executive summary

This project contains six MySQL queries for analyzing customer payment value,
purchase behavior, inactivity, lifetime value, monthly revenue movement, and
sales-representative attribution in the ClassicModels sample database. CSV
exports are available for churn, customer LTV, and sales-representative
attribution; their tables are shown below.

### Findings from the available exports

- **Churn:** 51 customers are classified as inactive and 47 as active. The
  query includes customers with orders and uses the latest order date in the
  dataset as its snapshot date.
- **Customer LTV:** Of the 98 customers in the export, 25 are Platinum, 53 are
  Gold, and 20 are Standard. Euro+ Shopping Channel has the highest listed LTV
  at 715,738.98.
- **Sales attribution:** Gerard Hernandez has the highest attributed revenue
  in the export at 1,112,003.81 across 7 managed customers.

These are descriptive results from the supplied exports; they do not establish
why customers became inactive or explain differences in representative
performance. Results for the other three queries have not been added yet.

### Questions this analysis is designed to answer

- How concentrated are customer payments across ABC value tiers?
- Which customer segments emerge from recency, order frequency, and spend?
- How many ordering customers are active versus inactive for more than 180 days?
- How do customers distribute across payment-based lifetime-value tiers?
- How does monthly payment revenue change compared with the previous month?
- How much payment revenue is attributed to each sales representative?

### Recommendations to evaluate once results are available

- Prioritize retention outreach for high-value customers classified as at-risk
  or inactive.
- Review the 51 inactive customers and prioritize outreach using customer
  value and account context.
- Review monthly revenue changes alongside customer mix before attributing
  growth or declines to a specific cause.
- Compare sales-representative revenue with managed-customer counts and other
  account context before interpreting performance differences.

These recommendations should be revisited as additional query results become
available.

## Project structure

```text
classicmodels-sales-customer-analytics/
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
    `-- (screenshots or charts to be added)
```

The output tables are previews in this README; `outputs/` contains only the
CSV exports. The `.gitkeep` in `assets/` preserves that folder until
screenshots or charts are added.

## Queries

| File | Analysis |
| --- | --- |
| `sql/01_pareto_abc_analysis.sql` | ABC tiers by customer payment value |
| `sql/02_rfm_segmentation.sql` | Customer RFM scores and segments |
| `sql/03_churn_inactivity_audit.sql` | Active versus inactive customer counts |
| `sql/04_tiered_customer_ltv.sql` | Payment-based customer LTV tiers |
| `sql/05_mom_revenue_growth.sql` | Month-over-month payment revenue growth |
| `sql/06_sales_rep_performance.sql` | Payment revenue attributed to sales representatives |

## Output previews

### Churn summary

| Customer status | Customer count |
| --- | ---: |
| Churned/Inactive | 51 |
| Active | 47 |

[View the full churn CSV](./outputs/churn%20summary.csv).

### Top 5 customers by lifetime value (preview)

| Customer name | Total LTV | Payments made | Average payment | LTV tier |
| :--- | ---: | ---: | ---: | :--- |
| Euro+ Shopping Channel | $715,738.98 | 13 | $55,056.84 | Platinum (High Value) |
| Mini Gifts Distributors Ltd. | $584,188.24 | 9 | $64,909.80 | Platinum (High Value) |
| Australian Collectors, Co. | $180,585.07 | 4 | $45,146.27 | Platinum (High Value) |
| Muscle Machine Inc | $177,913.95 | 4 | $44,478.49 | Platinum (High Value) |
| Dragon Souveniers, Ltd. | $156,251.03 | 4 | $39,062.76 | Platinum (High Value) |

*View the complete 98-customer breakdown in the [full LTV CSV](./outputs/ltv_customer_tiers.csv).*

### Sales representative attribution

| Employee # | Sales representative | Customers managed | Attributed revenue | Average payment |
| ---: | :--- | ---: | ---: | ---: |
| 1370 | Gerard Hernandez | 7 | $1,112,003.81 | $38,344.96 |
| 1165 | Leslie Jennings | 6 | $989,906.55 | $47,138.41 |
| 1401 | Pamela Castillo | 10 | $750,201.87 | $27,785.25 |
| 1501 | Larry Bott | 8 | $686,653.25 | $32,697.77 |
| 1504 | Barry Jones | 9 | $637,672.65 | $30,365.36 |
| 1323 | George Vanauf | 8 | $584,406.80 | $29,220.34 |
| 1337 | Loui Bondur | 6 | $569,485.75 | $29,972.93 |
| 1611 | Andy Fixter | 5 | $509,385.82 | $31,836.61 |
| 1612 | Peter Marsh | 5 | $497,907.16 | $35,564.80 |
| 1286 | Foon Yue Tseng | 7 | $488,212.67 | $28,718.39 |
| 1621 | Mami Nishi | 5 | $457,110.07 | $32,650.72 |
| 1216 | Steve Patterson | 6 | $449,219.13 | $29,947.94 |
| 1702 | Martin Gerard | 6 | $387,477.47 | $32,289.79 |
| 1188 | Julie Firrelli | 6 | $386,663.20 | $27,618.80 |
| 1166 | Leslie Thompson | 6 | $347,533.03 | $26,733.31 |

[View the full sales representative CSV](./outputs/sales_rep_attribution.csv).

## Running the queries

Run the SQL files in order in a MySQL client connected to the `classicmodels`
database. Export each result set from your SQL client as CSV under `outputs/`
and update the relevant README preview for GitHub display. Add screenshots or
charts under `assets/` after generating them.

The SQL files here are copies of the corresponding existing queries. The
original query files in the repository root have been left unchanged.
