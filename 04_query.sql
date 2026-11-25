--Management wants to know our global footprint. Can you write a query to find 
-- the total number of customers in each country? Return the country and the 
-- customer count, and sort it so the countries with the most customers appear first."

SELECT country, count(*) country_count
from customers
GROUP BY country
ORDER BY country_count DESC



