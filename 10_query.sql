/*
The HR team wants a clear report showing every employee alongside 
their direct manager's name. In the classicmodels database, the
 employees table has a reportsTo column that contains the employeeNumber 
 of that person's manager.
Can you write a query using a self-join on the employees table 
(using aliases like e for employees and m for managers) to display
 each employee's first and last name right next to their manager's 
 first and last name?
*/

SELECT e.employeeNumber,
    e.lastname employee_lastname,
    e.firstname employee_firstname,
    m.lastname manager_lastname,
    m.firstname manager_firstname
from employees e
    LEFT JOIN employees m on m.reportsto = e.employeenumber
ORDER BY e.reportsTo