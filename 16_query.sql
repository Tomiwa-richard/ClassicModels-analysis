/*
 The Business Scenario:
 Management wants to see if certain countries are much better
 (or worse) at converting registered leads into actual paying
 buyers. Remember earlier we saw 24 out of 122 registered 
 customers never placed an order—where are those 24 stalled leads located?
 */



SELECT country,
    count(DISTINCT c.customerNumber) total_customers,
    count(DISTINCT o.customerNumber) ordered_customers,
    count(DISTINCT p.customerNumber) paid_customers,
    ROUND(
        COUNT(DISTINCT o.customerNumber) * 100.0 / COUNT(DISTINCT c.customerNumber),
        1
    ) lead_to_order_pct
FROM customers c
    LEFT JOIN orders o on c.customerNumber = o.customerNumber
    left JOIN payments p on c.customerNumber = p.customerNumber
GROUP BY country
ORDER BY lead_to_order_pct DESC