-- Business question: How much customer revenue is attributed to each sales representative?
-- Tables: employees, customers, payments.
-- Assumptions: Revenue and average payment use recorded payments; representatives without assigned customers are excluded.
SELECT e.employeeNumber,
    CONCAT(e.firstName, ' ', e.lastName) AS sales_rep_name,
    COUNT(DISTINCT c.customerNumber) AS total_customers_managed,
    SUM(COALESCE(p.amount, 0)) AS total_revenue_attributed,
    ROUND(AVG(p.amount), 2) AS avg_payment_size
FROM employees e
    JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
    -- Preserve assigned customers even when they have no recorded payments.
    LEFT JOIN payments p ON c.customerNumber = p.customerNumber
GROUP BY e.employeeNumber,
    e.firstName,
    e.lastName
ORDER BY total_revenue_attributed DESC;