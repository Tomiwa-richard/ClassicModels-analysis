-- Write a CTE (product_rev) that calculates total revenue
-- (SUM(quantityOrdered * priceEach)) per productCode from orderdetails.
-- Then, in the outer query, show:productCode, revenue, cumulative_pct 
-- (using the window function formula above, rounded to 1 decimal place), 
-- and an abc_tier column using CASE WHEN:<= 80.0 - 'A (Top 80%)'<= 95.0 -
-- 'B (Next 15%)'ELSE $\rightarrow$ 'C (Bottom 5%)'


with product_rev as (
    select productCode,
        sum(quantityOrdered * priceEach) as revenue
    from orderdetails
    group by productCode
),
cumulative as (
    SELECT productCode,
        revenue,
        round(
            sum(revenue) over (
                order by revenue desc
            ) * 100.0 / sum(revenue) over (),
            1
        ) as cumulative_pct
    from product_rev
)
select cumulative.*,
    case
        when cumulative_pct <= 80.0 then 'A (Top 80%)'
        when cumulative_pct <= 95.0 then 'B (Next 15%)'
        else 'C (Bottom 5%)'
    end as abc_tier
from cumulative
