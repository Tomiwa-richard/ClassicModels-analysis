-- Business question: Which customers have the highest payment-based lifetime value?
-- Tables: customers, payments.
-- Assumptions: LTV is the sum of recorded payments; only customers with payment records are included; tiers use fixed $50,000 and $100,000 cutoffs.
-- Step 1: Aggregate payment-based LTV, payment count, and average payment per customer.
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