-- The product management team wants to know which items are moving the 
-- fastest. Can you pull the top 3 products based on the total quantity
--  ordered across all orders? We need to see the product name and the 
-- total quantity ordered, sorted from highest to lowest


SELECT productcode,
    productname,
    sum(quantityOrdered) total_quantity_ordered
from orderdetails
    JOIN products using (productcode)
GROUP BY productCode
ORDER BY total_quantity_ordered desc
LIMIT 3