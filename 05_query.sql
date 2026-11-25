-- The merchandising team wants to find the single best-selling product (by highest
--  total quantityOrdered) for each individual product line. Can you write a query
--  using a window function to return the productLine, productName, and their total
--  quantity ordered, ranked so we can isolate the #1 product in every category?


with cte1 as (
    select productname,
        productline,
        sum(quantityordered) total_quantity
    from orderdetails
        JOIN products using (productcode)
    group by productname,
        productline
),
ranked_product as (
    select *,
        ROW_NUMBER() OVER(
            PARTITION BY productLine
            ORDER BY total_quantity DESC
        ) rank_num
    from cte1
)
select *
from ranked_product
where rank_num = 1
order by total_quantity desc