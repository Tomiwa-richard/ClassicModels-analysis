/*
 The finance team wants to identify and rank customers based on their
 total payment value. Write a query using CTEs and a window function to
 calculate each customer's total payments and cumulative payment percentage,
 ordered from highest to lowest payer. Then classify each customer into an
 ABC tier:

 A (Top 80%): cumulative percentage <= 80.0
 B (Next 15%): cumulative percentage > 80.0 and <= 95.0
 C (Bottom 5%): cumulative percentage > 95.0

 Return the customer name, customer number, total payments,
 cumulative percentage, and ABC tier.
*/

with customer_payments as (
    select customerNumber,
        sum(amount) as total_payments
    from payments
    group by customerNumber
),
cumulative as (
    select customer_payments.*,
        round(
            sum(total_payments) over(
                order by total_payments DESC
            ) * 100.0 / sum(total_payments) over(),
            1
        ) as cumulative_pct
    from customer_payments
)
select cu.customername,
    cumulative.*,
    case
        when cumulative_pct <= 80.0 then 'A (Top 80%)'
        when cumulative_pct <= 95.0 then 'B (Next 15%)'
        else 'C (Bottom 5%)'
    end as abc_tier
from cumulative
    join customers cu on cumulative.customerNumber = cu.customerNumber