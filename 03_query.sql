-- Operations wants to check our fulfillment track record. Can you write a 
-- query to count how many orders currently have a status of 'Cancelled' versus 
-- 'Resolved'? Return the status name and the count for each, sorted by the highest count first


SELECT status,
    count(*) status_count
from orders
where status in('cancelled', 'resolved')
GROUP BY status
order by status_count DESC