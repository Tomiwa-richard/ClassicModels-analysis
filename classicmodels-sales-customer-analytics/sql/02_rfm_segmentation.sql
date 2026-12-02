-- Business question: Which customers are champions, loyal, new, at-risk, or hibernating?
-- Tables: orders, orderdetails.
-- Assumptions: Order value is quantityOrdered * priceEach; NTILE(5) creates five near-equal score groups among customers with orders.
-- Step 1: Aggregate latest order date, distinct order count, and order value per customer.
WITH rfm_raw AS (
SELECT customernumber,
    max(orderDate) recency,
    count(DISTINCT orderNumber) frequency,
    sum(quantityOrdered * priceEach) monetary
from orders
    JOIN orderdetails using (ordernumber)
group by customernumber
),
-- Step 2: Score recency, frequency, and monetary value into quintiles.
rfm_scores as (
select customernumber,
    -- Recent dates score higher; larger frequency and monetary values score higher.
    NTILE(5) over(order by recency desc ) as r_score,
    NTILE(5) over(order by frequency ) as f_score,
    NTILE(5) over(order by monetary ) as m_score    
from rfm_raw
)
SELECT 
    customerNumber,
    CONCAT(r_score, f_score, m_score) AS rfm_cell,
    CASE 
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At-Risk'
        ELSE 'General / Hibernating'
    END AS customer_segment
FROM rfm_scores;