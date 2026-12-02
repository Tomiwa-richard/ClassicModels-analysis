/*
 The finance team wants to evaluate customer lifetime value (LTV).
 Calculate each customer's total payment amount, number of payments made,
 and average payment amount. Return the customer number, customer name,
 total LTV, payment count, and average payment amount, ordered from highest
 to lowest LTV.
*/
with customer_ltv as (
SELECT c.customerNumber,
    c.customerName,
    SUM(p.amount) AS total_ltv,
    COUNT(p.checkNumber) AS total_payments_made,
    ROUND(AVG(p.amount), 2) AS avg_payment_amount
FROM customers c
    JOIN payments p ON c.customerNumber = p.customerNumber
GROUP BY c.customerNumber,
    c.customerName
ORDER BY total_ltv DESC
)
SELECT 
    customerName,
    total_ltv,
    total_payments_made,
    avg_payment_amount,
    CASE 
        WHEN total_ltv >= 100000 THEN 'Platinum (High Value)'
        WHEN total_ltv >= 50000 THEN 'Gold (Mid Value)'
        ELSE 'Standard (Low Value)'
    END AS ltv_tier
FROM customer_ltv
ORDER BY total_ltv DESC;