-- The merchandising team wants to find the single best-selling product (by highest
--  total quantityOrdered) for each individual product line. Can you write a query
--  using a window function to return the productLine, productName, and their total
--  quantity ordered, ranked so we can isolate the #1 product in every category?





with cte1 as (
    select productname,
        productline,
        sum(quantityordered) over(partition by productline) total_quantity_ordered,
        row_number() over(partition by productline) rank_num
    from orderdetails
        JOIN products using (productcode)
)
select productline,
    productname,
    total_quantity_ordered
from cte1
where rank_num = 1
