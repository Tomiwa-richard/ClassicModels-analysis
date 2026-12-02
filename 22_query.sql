/*
ab/testing
 As a learning exercise, compare two hypothetical customer groups using
 A/B-testing metrics. Assign customers to Control (A) or Variant (B) based
 on whether their customer number is odd or even, then calculate each
 group's total customers, converted customers, conversion rate, and average
 revenue per user (ARPU). Return the results for both groups. Note that this
 dataset does not record an actual randomized experiment, so these results
 should not be interpreted as evidence that one variant caused better results.
*/

WITH customer_split AS (
    SELECT 
        c.customerNumber,
        -- 1. Split customers into two random groups (Odd = Control, Even = Variant)
        CASE 
            WHEN c.customerNumber % 2 = 1 THEN 'Control (A)' 
            ELSE 'Variant (B)' 
        END AS experiment_group
    FROM customers c
),
experiment_performance AS (
    SELECT 
        cs.experiment_group,
        -- 2. Count total users assigned to each group
        COUNT(DISTINCT cs.customerNumber) AS total_users,
        -- 3. Count how many unique customers actually placed an order (Converted)
        COUNT(DISTINCT o.customerNumber) AS converted_users,
        -- 4. Sum up total money spent by each group
        SUM(COALESCE(p.amount, 0)) AS total_group_revenue
    FROM customer_split cs
    LEFT JOIN orders o ON cs.customerNumber = o.customerNumber
    LEFT JOIN payments p ON cs.customerNumber = p.customerNumber
    GROUP BY cs.experiment_group
)
-- 5. Calculate final conversion rates and Average Revenue Per User (ARPU)
SELECT 
    experiment_group,
    total_users,
    converted_users,
    ROUND(converted_users * 100.0 / total_users, 2) AS conversion_rate_percentage,
    ROUND(total_group_revenue / total_users, 2) AS arpu_average_revenue_per_user
FROM experiment_performance;