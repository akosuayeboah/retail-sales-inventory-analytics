-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.


--- 1. Count orders by status
SELECT order_status, COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- 2. Completed-order revenue in 2025
SELECT CAST(SUM(I.quantity * I.unit_price * (1 - I.discount_pct)) AS DECIMAL(18,2)) AS total_revenue
FROM orders AS O
INNER JOIN order_items AS I ON O.order_id = I.order_id
WHERE O.order_status = 'Completed'
  AND O.order_date >= '20250101' AND O.order_date < '20260101';

-- 3. Monthly sales performance
SELECT YEAR(O.order_date) AS sales_year, MONTH(O.order_date) AS sales_month,
       CAST(SUM(I.quantity * I.unit_price * (1 - I.discount_pct)) AS DECIMAL(18,2)) AS total_revenue,
       COUNT(DISTINCT O.order_id) AS total_orders,
       CAST(SUM(I.quantity * I.unit_price * (1 - I.discount_pct)) / NULLIF(COUNT(DISTINCT O.order_id), 0) AS DECIMAL(18,2)) AS average_order_value
FROM orders AS O
INNER JOIN order_items AS I ON O.order_id = I.order_id
WHERE O.order_status = 'Completed'
GROUP BY YEAR(O.order_date), MONTH(O.order_date)
ORDER BY total_revenue DESC;

-- 6. Store sales performance
SELECT S.store_id, store_name,store_state, COUNT(DISTINCT O.order_id) AS total_orders,  
CAST(SUM(I.quantity * I.unit_price *(1-I.discount_pct))AS DECIMAL (18,2)) AS total_revenue,
CAST(SUM(I.quantity * I.unit_price *(1-I.discount_pct))/NULLIF(COUNT(DISTINCT O.order_id), 0) AS DECIMAL (18,2))  AS average_order_value
FROM orders AS O
JOIN order_items AS I
ON O.order_id = I.order_Id
INNER JOIN Stores AS S 
ON O.store_id = S.store_id
WHERE O.order_status ='Completed'
GROUP BY S.store_id, store_name, store_state
ORDER BY total_revenue DESC;
