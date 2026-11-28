-- Database: classicmodels
USE classicmodels;

-- Query 01
-- Question: The leadership team wants to identify our highest-value clients.
-- Can you pull a list of the top 5 customers based on their total payment
-- amount? We need to see their customer name and their total amount paid,
-- sorted from highest to lowest.
SELECT
    customernumber,
    customerName,
    SUM(amount) AS total_payment
FROM payments p
JOIN customers USING (customernumber)
GROUP BY customerNumber
ORDER BY total_payment DESC
LIMIT 5;

-- Query 02
-- Question: The product management team wants to know which items are moving
-- the fastest. Can you pull the top 3 products based on the total quantity
-- ordered across all orders? We need to see the product name and the total
-- quantity ordered, sorted from highest to lowest.
SELECT
    productcode,
    productname,
    SUM(quantityOrdered) AS total_quantity_ordered
FROM orderdetails
JOIN products USING (productcode)
GROUP BY productCode
ORDER BY total_quantity_ordered DESC
LIMIT 3;

-- Query 03
-- Question: Operations wants to check our fulfillment track record. Can you
-- write a query to count how many orders currently have a status of
-- 'Cancelled' versus 'Resolved'? Return the status name and the count for
-- each, sorted by the highest count first.
SELECT
    status,
    COUNT(*) AS status_count
FROM orders
WHERE status IN ('cancelled', 'resolved')
GROUP BY status
ORDER BY status_count DESC;

-- Query 04
-- Question: Management wants to know our global footprint. Can you write a
-- query to find the total number of customers in each country? Return the
-- country and the customer count, and sort it so the countries with the
-- most customers appear first.
SELECT
    country,
    COUNT(*) AS country_count
FROM customers
GROUP BY country
ORDER BY country_count DESC;

-- Query 05
-- Question: The merchandising team wants to find the single best-selling
-- product (by highest total quantityOrdered) for each individual product
-- line. Can you write a query using a window function to return the
-- productLine, productName, and their total quantity ordered, ranked so we
-- can isolate the #1 product in every category?
WITH cte1 AS (
    SELECT
        productname,
        productline,
        SUM(quantityordered) AS total_quantity
    FROM orderdetails
    JOIN products USING (productcode)
    GROUP BY productname, productline
),
ranked_product AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY productLine
            ORDER BY total_quantity DESC
        ) AS rank_num
    FROM cte1
)
SELECT *
FROM ranked_product
WHERE rank_num = 1
ORDER BY total_quantity DESC;

-- Query 06
-- Question: Finance wants to see how our total revenue has accumulated day
-- by day. Can you write a query using a window function to show each
-- individual payment date (paymentDate), the daily payment amount (amount),
-- and a running total (cumulative sum) of payments over time, ordered
-- chronologically?
SELECT
    *,
    SUM(amount) OVER (ORDER BY paymentDate) AS running_total
FROM payments;

-- Query 07
-- Question: Leadership wants to track our monthly performance momentum. Can
-- you write a query that aggregates total payments by month (year and month),
-- and uses the LAG() window function to display the previous month's revenue
-- right alongside the current month's revenue so we can compare them?
WITH monthly_total_payment AS (
    SELECT
        YEAR(paymentDate) AS payment_year,
        MONTH(paymentDate) AS payment_month,
        SUM(amount) AS total_payment
    FROM payments
    GROUP BY YEAR(paymentDate), MONTH(paymentDate)
),
previous_month AS (
    SELECT
        *,
        LAG(total_payment) OVER (
            ORDER BY payment_year, payment_month
        ) AS lag_month
    FROM monthly_total_payment
)
SELECT
    *,
    ROUND(
        (total_payment - lag_month) / lag_month * 100.0,
        2
    ) AS mom_growth_percentage
FROM previous_month;

-- Query 08
-- Question: Management wants to know if our monthly revenue growth is being
-- driven by brand-new customers placing their very first order, or by
-- existing/returning customers coming back for more. Can you write a query
-- that categorizes each customer's orders by month, and tags whether that
-- order was their 'First Order' (New) or a 'Repeat Order' (Returning)?
WITH customers_order_month AS (
    SELECT
        customerNumber,
        orderNumber,
        orderDate,
        ROW_NUMBER() OVER (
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

-- Query 09
-- Question: Management wants to figure out which products are frequently
-- purchased together in the same order so they can design product bundles.
-- Can you write a query using a self-join on the orderdetails table to find
-- pairs of different products (productCode) that appear in the exact same
-- orderNumber, along with how many times each pair was bought together?
-- Each pair should appear only once, and a product should not be paired
-- with itself.
SELECT
    od1.productCode AS product_A,
    od2.productCode AS product_B,
    COUNT(*) AS product_bought_together
FROM orderdetails od1
JOIN orderdetails od2
    ON od1.orderNumber = od2.orderNumber
    AND od1.productCode < od2.productCode
GROUP BY od1.productCode, od2.productCode
ORDER BY product_bought_together DESC;

-- Query 10
-- Question: The HR team wants a clear report showing every employee
-- alongside their direct manager's name. In the classicmodels database,
-- the employees table has a reportsTo column containing the employeeNumber
-- of that person's manager. Use a self-join to display each employee's
-- first and last name beside their manager's first and last name.
SELECT
    e.employeeNumber,
    e.lastName AS employee_lastname,
    e.firstName AS employee_firstname,
    m.lastName AS manager_lastname,
    m.firstName AS manager_firstname
FROM employees e
LEFT JOIN employees m
    ON e.reportsTo = m.employeeNumber
ORDER BY e.reportsTo;

-- Query 11
-- Question: The marketing team wants to run a joint local promotion or
-- referral test. They want a report showing pairs of different customers
-- (customerNumber and customerName) who live in the exact same city.
-- Use a self-join on customers to pair up customers who share a city,
-- without pairing a customer with themselves or listing reverse duplicates.
SELECT
    c1.customerNumber AS customer_a_id,
    c1.customerName AS customer_a_name,
    c2.customerNumber AS customer_b_id,
    c2.customerName AS customer_b_name,
    c1.city
FROM customers c1
JOIN customers c2
    ON c1.city = c2.city
    AND c1.customerNumber < c2.customerNumber
ORDER BY c1.city, c1.customerNumber, c2.customerNumber;

-- Query 12
-- Question: The retention team wants to analyze customer cohorts. Find each
-- customer's first order month and compare it with every month they place
-- orders. Return the cohort month and the number of distinct active
-- customers in months 0 through 3 after their first order.
WITH customer_cohorts AS (
    SELECT
        customerNumber,
        DATE_FORMAT(MIN(orderDate), '%Y-%m-01') AS cohort_month
    FROM orders
    GROUP BY customerNumber
),
customer_activities AS (
    SELECT
        o.customerNumber,
        c.cohort_month,
        DATE_FORMAT(o.orderDate, '%Y-%m-01') AS activity_month,
        TIMESTAMPDIFF(
            MONTH,
            c.cohort_month,
            DATE_FORMAT(o.orderDate, '%Y-%m-01')
        ) AS cohort_index
    FROM orders o
    JOIN customer_cohorts c
        ON o.customerNumber = c.customerNumber
)
SELECT
    cohort_month,
    COUNT(DISTINCT CASE WHEN cohort_index = 0 THEN customerNumber END) AS month_0,
    COUNT(DISTINCT CASE WHEN cohort_index = 1 THEN customerNumber END) AS month_1,
    COUNT(DISTINCT CASE WHEN cohort_index = 2 THEN customerNumber END) AS month_2,
    COUNT(DISTINCT CASE WHEN cohort_index = 3 THEN customerNumber END) AS month_3
FROM customer_activities
GROUP BY cohort_month
ORDER BY cohort_month;

-- Query 13
-- Question: Using the ClassicModels sales data, calculate an RFM (recency,
-- frequency, and monetary) score for each customer. Use their latest order
-- date, number of distinct orders, and total order value, then divide each
-- RFM measure into five score groups with NTILE(5). Combine the three scores
-- into an rfm_cell and classify each customer as a Champion, Loyal Customer,
-- New Customer, At-Risk customer, or General / Hibernating customer.
WITH rfm_raw AS (
    SELECT
        customerNumber,
        MAX(orderDate) AS recency,
        COUNT(DISTINCT orderNumber) AS frequency,
        SUM(quantityOrdered * priceEach) AS monetary
    FROM orders
    JOIN orderdetails USING (orderNumber)
    GROUP BY customerNumber
),
rfm_scores AS (
    SELECT
        customerNumber,
        NTILE(5) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency) AS f_score,
        NTILE(5) OVER (ORDER BY monetary) AS m_score
    FROM rfm_raw
)
SELECT
    customerNumber,
    CONCAT(r_score, f_score, m_score) AS rfm_cell,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
        WHEN r_score >= 3 AND f_score >= 3 THEN 'Loyal Customers'
        WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'At-Risk'
        ELSE 'General / Hibernating'
    END AS customer_segment
FROM rfm_scores;

-- Query 14
-- Question: The finance team wants to segment customers based on their
-- payment behavior. For each customer, calculate a 4-point RFM profile using
-- the latest payment date (recency), number of payments (frequency), and
-- total amount paid (monetary). Use NTILE(4) to assign the R, F, and M
-- scores, combine them into an rfm_cells value, and classify each customer
-- as VIP Payers, Reliable Payers, Slowing Down, or Low Priority.
WITH rfm_raw AS (
    SELECT
        customerNumber,
        MAX(paymentDate) AS recency,
        COUNT(checkNumber) AS frequency,
        SUM(amount) AS monetary
    FROM payments
    GROUP BY customerNumber
),
rfm_scores AS (
    SELECT
        customernumber,
        customername,
        NTILE(4) OVER (ORDER BY recency DESC) AS r_score,
        NTILE(4) OVER (ORDER BY frequency) AS f_score,
        NTILE(4) OVER (ORDER BY monetary) AS m_score
    FROM rfm_raw
    JOIN customers USING (customerNumber)
)
SELECT
    customerNumber,
    customerName,
    CONCAT(r_score, f_score, m_score) AS rfm_cells,
    CASE
        WHEN r_score = 4 AND f_score = 4 AND m_score = 4 THEN 'VIP Payers'
        WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Reliable Payers'
        WHEN r_score <= 2 AND f_score >= 3 THEN 'Slowing Down'
        ELSE 'Low Priority'
    END AS payer_tier
FROM rfm_scores;

    -- Query 15
    -- Question: The sales and finance teams want an overview of customer
    -- engagement. Write a query to compare the total number of customers with
    -- the number of customers who have placed orders and the number who have
    -- made payments. Calculate the percentage of customers who have placed an
    -- order and count the customers with an order status of "Shipped".
    SELECT
        COUNT(DISTINCT c.customerNumber) AS total_customers,
        COUNT(DISTINCT o.customerNumber) AS ordered_customers,
        COUNT(DISTINCT p.customerNumber) AS total_payments,
        ROUND(
            COUNT(DISTINCT o.customerNumber) * 100.0 / COUNT(DISTINCT c.customerNumber),
            1
        ) AS ordered_customer_percentage,
        COUNT(DISTINCT CASE
            WHEN o.status = 'Shipped' THEN o.customerNumber
        END) AS shipped_customer
    FROM customers c
    LEFT JOIN orders o ON c.customerNumber = o.customerNumber
    LEFT JOIN payments p ON c.customerNumber = p.customerNumber;
