/*
Using the ClassicModels sales data, calculate an RFM (recency, frequency,
and monetary) score for each customer. Use their latest order date, number
of distinct orders, and total order value, then divide each RFM measure
into five score groups with NTILE(5). Combine the three scores into an
rfm_cell and classify each customer as a Champion, Loyal Customer,
New Customer, At-Risk customer, or General / Hibernating customer.
*/

WITH rfm_raw AS (
SELECT customernumber,
    max(orderDate) recency,
    count(DISTINCT orderNumber) frequency,
    sum(quantityOrdered * priceEach) monetary
from orders
    JOIN orderdetails using (ordernumber)
group by customernumber
),
rfm_scores as (
select customernumber,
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