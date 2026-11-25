-- Finance wants to see how our total revenue has accumulated day by day.
--  Can you write a query using a window function to show each individual 
-- payment date (paymentDate), the daily payment amount (amount), and a 
-- running total (cumulative sum) of payments over time, ordered chronologically?


SELECT *,
sum(amount) OVER(ORDER BY paymentDate ) running_total
from payments



