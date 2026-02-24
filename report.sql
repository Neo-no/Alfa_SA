SELECT
  b.branch_id,
  b.address,
  COUNT(c.collection_id) AS deliveries_count,
  ISNULL(SUM(c.collection_amount), 0) AS delivered_amount
FROM branch b
LEFT JOIN collection c
  ON c.branch_id = b.branch_id
  AND c.confirmed_at >= DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1)
  AND c.confirmed_at < DATEADD(MONTH, 1, DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1))
GROUP BY b.branch_id, b.address
ORDER BY b.branch_id;
