/*
Can you write a quick query (or a CTE) that finds each customerNumber 
alongside the very first month they ever placed an order?
(Hint: Use MIN(orderDate) to find their first order, and DATE_FORMAT
(..., '%Y-%m-01') to snap that date to the 1st of the month so it's easy to group by later!)
*/
with customer_cohort as (
    SELECT customerNumber,
        min(orderDate) as first_order,
        date_format (min(orderDate), '%Y-%m-01') cohort_month
    from orders
    GROUP BY customerNumber
    ORDER BY cohort_month
)
    SELECT o.customerNumber,
        o.orderDate,
        date_format(o.orderDate, '%Y-%m-01') activity_month,
        cohort_month
    from orders o
        JOIN customer_cohort c ON o.customerNumber = c.customernumber



-- pivot it and put in a usefull format

WITH customer_cohorts AS (
    -- Step 1: Find each customer's cohort (birth) month
    SELECT 
        customerNumber,
        DATE_FORMAT(MIN(orderDate), '%Y-%m-01') AS cohort_month
    FROM orders
    GROUP BY customerNumber
),
customer_activities AS (
    -- Step 2: Join every order to the cohort month and calculate months passed (index)
    SELECT 
        o.customerNumber,
        c.cohort_month,
        DATE_FORMAT(o.orderDate, '%Y-%m-01') AS activity_month,
        TIMESTAMPDIFF(MONTH, c.cohort_month, DATE_FORMAT(o.orderDate, '%Y-%m-01')) AS cohort_index
    FROM orders o
    JOIN customer_cohorts c 
        ON o.customerNumber = c.customerNumber
)
-- Step 3: Count unique active customers by Cohort Month and Cohort Index
SELECT 
    cohort_month,
    COUNT(DISTINCT CASE WHEN cohort_index = 0 THEN customerNumber END) AS month_0,
    COUNT(DISTINCT CASE WHEN cohort_index = 1 THEN customerNumber END) AS month_1,
    COUNT(DISTINCT CASE WHEN cohort_index = 2 THEN customerNumber END) AS month_2,
    COUNT(DISTINCT CASE WHEN cohort_index = 3 THEN customerNumber END) AS month_3
FROM customer_activities
GROUP BY cohort_month
ORDER BY cohort_month;













