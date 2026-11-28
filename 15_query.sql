/*
The sales and finance teams want an overview of customer engagement.
Write a query to compare the total number of customers with the number
of customers who have placed orders and the number who have made payments.
Calculate the percentage of customers who have placed an order and count
the customers with an order status of "Shipped".
*/

SELECT count(DISTINCT c.customerNumber) total_customers,
    count(DISTINCT o.customerNumber) ordered_customers,
    count(DISTINCT p.customerNumber) total_payments,
    ROUND(
        COUNT(DISTINCT o.customerNumber) * 100.0 / COUNT(DISTINCT c.customerNumber),
        1
    ),
    count(
        DISTINCT CASE
            WHEN o.status = 'shipped' THEN o.customerNumber
        end
    ) as shipped_customer
FROM customers c
    LEFT JOIN orders o on c.customerNumber = o.customerNumber
    left JOIN payments p on c.customerNumber = p.customerNumber