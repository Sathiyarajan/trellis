WITH counts AS (
  SELECT
    customer_id,
    product_id,
    COUNT(*) AS cnt,
    RANK() OVER (PARTITION BY customer_id ORDER BY COUNT(*) DESC) AS rnk
  FROM Orders
  GROUP BY customer_id, product_id
)
SELECT c.customer_id, c.product_id, p.product_name
FROM counts c
JOIN Products p ON p.product_id = c.product_id
WHERE c.rnk = 1
ORDER BY c.customer_id, c.product_id;
