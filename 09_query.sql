/*
"Management wants to figure out which products are frequently purchased 
together in the same order so they can design product bundles. Can you 
write a query using a self-join on the orderdetails table to find pairs 
of different products (productCode) that appear in the exact same orderNumber,
 along with how many times each pair was bought together?
To keep the results clean, make sure each pair only appears once 
(e.g., avoid listing both Product A + Product B and Product B + Product A,
 and make sure a product isn't paired with itself)."
*/
SELECT o.productCode as product_A,
    od.productCode as product_B,
    count(*) product_bought_together
FROM orderdetails o
    join orderdetails od on o.ordernumber = od.ordernumber
    and o.productCode < od.productCode
GROUP BY o.productCode,
    od.productCode
order BY product_bought_together DESC