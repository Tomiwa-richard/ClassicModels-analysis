-- The leadership team wants to identify our highest-value clients.
--  Can you pull a list of the top 5 customers based on their total 
-- payment amount? We need to see their customer name and their 
-- total amount paid, sorted from highest to lowest.


SELECT customernumber,
    customerName,
    sum(amount) total_payment
from payments p
    JOIN customers using (customernumber)
GROUP BY customerNumber
ORDER BY total_payment DESC
limit 5