-- Business question: How many ordering customers are active or inactive for over 180 days?
-- Tables: orders.
-- Assumptions: Snapshot date is MAX(orderDate) in the dataset; customers with no orders are not included.
-- Step 1: Find each ordering customer's latest order date.
with customer_activity as (
    select customernumber,
        max(orderdate) as latest_order_date
    from orders
    group by customernumber
),
-- Step 2: Calculate inactivity relative to the dataset's latest order date.
days_inactive as (
    select customernumber,
        latest_order_date,
        -- DATEDIFF uses the most recent order in the dataset as the audit snapshot.
        datediff(
            (
                SELECT max(orderdate)
                from orders
            ),
            latest_order_date
        ) as days_since_last_order
    from customer_activity
),
-- Step 3: Apply the 180-day status rule before counting customers.
status as (
    select customernumber,
        latest_order_date,
        days_since_last_order,
        case
            when days_since_last_order > 180
            or latest_order_date is null then 'Churned/Inactive'
            else 'Active'
        end as customer_status
    from days_inactive
)
select customer_status,
    count(customer_status) as customer_count
from status
group by customer_status