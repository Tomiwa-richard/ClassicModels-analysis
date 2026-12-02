-- Business question: Which customers account for the largest share of payments?
-- Tables: payments, customers.
-- Assumptions: Customer value is total recorded payments; ABC cutoffs are 80% and 95% of cumulative payment value.
-- Step 1: Aggregate total payments per customer.
with customer_payments as (
    select customerNumber,
        sum(amount) as total_payments
    from payments
    group by customerNumber
),
-- Step 2: Calculate each customer's cumulative share of total payments.
cumulative as (
    select customer_payments.*,
        -- Descending order puts the highest-paying customers first in the cumulative share.
        round(
            sum(total_payments) over(
                order by total_payments DESC
            ) * 100.0 / sum(total_payments) over(),
            1
        ) as cumulative_pct
    from customer_payments
)
-- Step 3: Add customer names and assign ABC tiers.
select cu.customername,
    cumulative.*,
    case
        when cumulative_pct <= 80.0 then 'A (Top 80%)'
        when cumulative_pct <= 95.0 then 'B (Next 15%)'
        else 'C (Bottom 5%)'
    end as abc_tier
from cumulative
    join customers cu on cumulative.customerNumber = cu.customerNumber