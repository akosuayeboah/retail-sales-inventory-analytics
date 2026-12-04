-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.

-- 4. Top five products by revenue
SELECT  TOP 5 
P.product_id,
P.product_name,
SUM(quantity) AS total_quantity_sold, 
CAST(SUM(quantity * I.unit_price *(1-discount_pct)) AS DECIMAL(18,2)) AS total_revenue
FROM order_items I
JOIN orders AS O
ON I.order_id = O.order_id
INNER JOIN Products P
ON I.product_id = P.product_id
WHERE O.order_status = 'Completed'
GROUP BY P.product_id,P.product_name
ORDER BY total_revenue DESC;

-- 5. Revenue by product category
SELECT P.category AS product_category, SUM(quantity) AS total_unit_sold, CAST(SUM( quantity * I.unit_price *(1-discount_pct)) AS DECIMAL (18,2)) AS total_revenue,
   COUNT(DISTINCT O.order_id) AS number_of_orders
FROM orders AS O
JOIN order_items AS I 
ON O.order_id = I.order_id
INNER JOIN products AS P
ON I.product_id = P.product_id
WHERE O.order_status ='Completed'
GROUP BY P.category
ORDER BY total_revenue DESC;
