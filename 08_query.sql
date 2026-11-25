/*
Management wants to know if our monthly revenue growth is being driven by 
brand-new customers placing their very first order, or by existing/returning 
customers coming back for more. Can you write a query that categorizes 
each customer's orders by month, and tags whether that order was their 
'First Order' (New) or a 'Repeat Order' (Returning)
*/

WITH customers_order_month AS (
    SELECT 
        customerNumber,
        orderNumber,
        orderDate,
        ROW_NUMBER() OVER(
            PARTITION BY customerNumber 
            ORDER BY orderDate
        ) AS rank_num
    FROM orders
),
classified_orders AS (
    SELECT 
        customerNumber,
        orderNumber,
        orderDate,
        DATE_FORMAT(orderDate, '%Y-%m') AS order_month,
        CASE 
            WHEN rank_num = 1 THEN 'New'
            ELSE 'Returning'
        END AS customer_type
    FROM customers_order_month
)
SELECT 
    order_month,
    customer_type,
    COUNT(orderNumber) AS total_orders
FROM classified_orders
GROUP BY order_month, customer_type
ORDER BY order_month, customer_type;