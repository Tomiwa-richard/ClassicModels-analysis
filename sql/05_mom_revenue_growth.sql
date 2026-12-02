-- Business question: How does monthly payment revenue change from the previous month?
-- Tables: payments.
-- Assumptions: Months without payment rows are not filled in; LAG compares consecutive months present in the results.
-- Step 1: Aggregate recorded payments by calendar year and month.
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
-- Step 2: Add the previous available month's revenue for the growth calculation.
previous_month AS(
    SELECT *,
        -- The first available month has no prior value, so its growth percentage is NULL.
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