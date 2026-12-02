/*
 The retention team wants to classify customers by their purchasing activity.
 Use CTEs to find each customer's latest order date and calculate how many
 days it has been since their last order, relative to the most recent order
 in the entire dataset. Then classify customers as 'Churned/Inactive' if
 they have been inactive for more than 180 days and 'Active' otherwise.
 Return the customer status and the number of customers in each category.
*/

with customer_activity as (
    select customernumber,
        max(orderdate) as latest_order_date
    from orders
    group by customernumber
),
days_inactive as (
    select customernumber,
        latest_order_date,
        datediff(
            (
                SELECT max(orderdate)
                from orders
            ),
            latest_order_date
        ) as days_since_last_order
    from customer_activity
),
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