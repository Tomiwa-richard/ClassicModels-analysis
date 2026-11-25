/*
 The marketing team wants to run a joint local promotion or referral test.
 They want a report showing pairs of different customers (customerNumber 
 and customerName) who happen to live in the exact same city.
 Can you write a query using a self-join on the customers table to pair 
 up customers who share the same city? Just like our product basket analysis,
 make sure a customer isn't paired with themselves, and avoid reverse 
 duplicates (e.g., if Customer A + Customer B is listed, don't list
 Customer B + Customer A)
 */

SELECT c1.customerNumber AS customer_a_id,
    c1.customerName AS customer_a_name,
    c2.customerNumber AS customer_b_id,
    c2.customerName AS customer_b_name,
    c1.city
from customers c1
    left JOIN customers c2 ON c1.city = c2.city
    and c1.customerNumber < c2.customerNumber