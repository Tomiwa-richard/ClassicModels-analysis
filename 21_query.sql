/*
 The finance team wants to evaluate customer lifetime value (LTV).
 Calculate each customer's total payment amount, number of payments made,
 and average payment amount. Return the customer number, customer name,
 total LTV, payment count, and average payment amount, ordered from highest
 to lowest LTV.
*/
SELECT c.customerNumber,
    c.customerName,
    SUM(p.amount) AS total_ltv,
    COUNT(p.checkNumber) AS total_payments_made,
    ROUND(AVG(p.amount), 2) AS avg_payment_amount
FROM customers c
    JOIN payments p ON c.customerNumber = p.customerNumber
GROUP BY c.customerNumber,
    c.customerName
ORDER BY total_ltv DESC;