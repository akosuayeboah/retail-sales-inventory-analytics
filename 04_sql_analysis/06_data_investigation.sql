-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.

-- Orders without matching order items
SELECT
    O.order_id,
    O.order_date,
    O.order_status,
    O.customer_id
FROM orders AS O
LEFT JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE I.order_id IS NULL;

-- Inspect raw items for example order
SELECT *
FROM raw_order_items
WHERE order_id = 70048;

-- Inspect products at example price
SELECT
    product_id,
    product_name,
    category,
    unit_price
FROM products
WHERE unit_price = 429.59;
