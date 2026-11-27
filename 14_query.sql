/*
The finance team wants to segment customers based on their payment behavior.
For each customer, calculate a 4-point RFM profile using the latest payment
date (recency), number of payments (frequency), and total amount paid
(monetary). Use NTILE(4) to assign the R, F, and M scores, combine them into
an rfm_cells value, and classify each customer as VIP Payers, Reliable Payers,
Slowing Down, or Low Priority.
*/

WITH rfm_raw AS (
SELECT customerNumber,
    max(paymentDate) as recency,
    count(checkNumber) as frequency,
    sum(amount) monetary
from payments
GROUP BY customerNumber
),
rfm_scores as (
SELECT customernumber,
    customername,
    NTILE(4) over(order by recency desc) r_score,
    NTILE(4) over(order by frequency ) f_score,
    NTILE(4) over(order by monetary ) m_score
from rfm_raw
JOIN customers using (customernumber)
)
select customernumber,
    customerName,
    concat(r_score, f_score, m_score) rfm_cells,
case 
    when r_score = 4 and f_score = 4 AND m_score = 4 THEN 'VIP Payers'
    when r_score >=3 and f_score >=3 AND m_score >=3 THEN 'Reliable Payers'
    when r_score <=2 and f_score >=3  THEN 'Slowing Down'
    ELSE 'Low Priority'
end as payer_tier
from rfm_scores









