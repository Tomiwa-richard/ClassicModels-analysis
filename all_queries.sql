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
