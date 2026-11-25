-- Leadership wants to track our monthly performance momentum. 
-- Can you write a query that aggregates total payments by month 
-- (year and month), and uses the LAG() window function to display 
-- the previous month's revenue right alongside the current month's 
-- revenue so we can compare them?

with monthly_total_payment AS (
    SELECT YEAR(paymentDate) payment_year,
        MONTH(paymentDate) payment_month,
        sum(amount) total_payment
    from payments
    GROUP BY YEAR(paymentdate),
        MONTH(paymentDate)
    ORDER BY payment_year,
        payment_month
),
previous_month AS(
    SELECT *,
        lag(total_payment) OVER(
            order by payment_year,
                payment_month
        ) lag_month
    from monthly_total_payment
)
SELECT *,
    round(
        (total_payment - lag_month) / lag_month * 100.0,
        2
    ) AS mom_growth_percentage
FROM previous_month;