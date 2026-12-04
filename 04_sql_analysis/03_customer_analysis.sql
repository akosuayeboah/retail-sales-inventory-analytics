-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.
GO
-- 7. Top ten customers by spending
SELECT TOP 10 O.customer_id,C.customer_name, COUNT(DISTINCT I.order_id) AS total_orders,
CAST(SUM( I.quantity * I.unit_price *(1- I.discount_pct)) AS DECIMAL (18,2)) AS total_spent,
CAST(SUM( I.quantity * I.unit_price *(1- I.discount_pct))/NULLIF(COUNT(DISTINCT I.order_id), 0)AS DECIMAL (18,2)) AS average_order_value
FROM orders AS O 
JOIN order_items AS I 
ON O.order_id = I.order_id
INNER JOIN customers AS C
ON O.customer_id = C.customer_id
WHERE O.order_status ='Completed'
GROUP BY O.customer_id, customer_name
ORDER BY total_spent DESC;
