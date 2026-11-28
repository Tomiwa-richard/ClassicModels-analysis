/*
 In classicmodels, every active customer is assigned to a sales 
 representative (c.salesRepEmployeeNumber links to e.employeeNumber). 
 Management wants to know: Are certain sales reps failing to convert 
 their assigned leads into paying customers—or are those 24 stalled 
 leads actually unassigned (NULL)?
 */
SELECT e.employeeNumber,
    concat(e.firstname, ' ', lastName) full_name,
    count(DISTINCT c.customerNumber) assigned_leads,
    count(DISTINCT o.customerNumber) ordered_customers,
    count(DISTINCT p.customerNumber) payed_customers,
    round(
        count(DISTINCT o.customernumber) * 100.0 / count(distinct c.customernumber),
        1
    ) as lead_to_order_pct
from customers c
    LEFT JOIN employees e on c.salesRepEmployeeNumber = e.employeeNumber
    LEFT JOIN orders o on c.customerNumber = o.customerNumber
    LEFT JOIN payments p ON o.customerNumber = p.customerNumber
GROUP BY e.employeeNumber
ORDER BY lead_to_order_pct ASC