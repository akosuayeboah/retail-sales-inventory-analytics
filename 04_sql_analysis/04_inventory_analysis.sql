-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.

-- 8. Inventory stock classification
SELECT P.product_id,P.product_name,store_name, quantity_on_hand, P.reorder_level,
CASE 
   WHEN I.quantity_on_hand = 0 THEN 'Out of Stock'
   WHEN quantity_on_hand < P.reorder_level THEN 'Reorder Required'
   WHEN quantity_on_hand = P.reorder_level THEN 'At Reorder Level'
ELSE 'Healthy Stock'
END AS stock_status
FROM products AS P
JOIN inventory I 
ON P.product_id = I.product_id
INNER JOIN stores AS S
ON I.store_id = S.store_id
ORDER BY quantity_on_hand ASC;

-- 9. Products below reorder level
SELECT p.product_id, product_name,store_name, quantity_on_hand,reorder_level, (reorder_level-quantity_on_hand) AS quantity_to_reorder
FROM products AS P
JOIN inventory I 
ON P.product_id = I.product_id
INNER JOIN stores AS S
ON I.store_id = S.store_id
WHERE quantity_on_hand < reorder_level
ORDER BY quantity_to_reorder DESC;
