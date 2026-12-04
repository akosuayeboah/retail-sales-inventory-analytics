-- Retail Sales and Inventory Analytics
-- 03 - Load cleaned data in dependency order
-- Microsoft SQL Server / T-SQL

-- Prerequisite: import all seven CSVs as raw_* tables in this database.
-- Run once against empty final tables after reviewing the profiling results.
USE RetailAnalyticsDB;
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;

INSERT INTO suppliers
(
    supplier_id,
    supplier_name,
    supplier_state
)
SELECT DISTINCT
    supplier_id,
    supplier_name,
    supplier_state
FROM raw_suppliers;

insert into customers(
customer_id,
customer_name,
email,
state)

select distinct 
customer_id,
customer_name,
email,
state
from raw_customers;

INSERT INTO stores
(
    store_id,
    store_name,
    store_state
)
SELECT DISTINCT
    store_id,
    store_name,
    state
FROM raw_stores;

INSERT INTO products
(
    product_id,
    sku,
    product_name,
    category,
    unit_price,
    reorder_level,
    supplier_id
)
SELECT DISTINCT
    product_id,
    sku,
    product_name,
    category,
    unit_price,
    reorder_level,
    supplier_id
FROM raw_products;

INSERT INTO orders
(
    order_id,
    order_date,
    order_status,
    store_id,
    customer_id
)
SELECT DISTINCT
    order_id,
    CAST(order_date AS DATE),
    order_status,
    store_id,
    customer_id
FROM raw_orders;

INSERT INTO order_items
(
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct
)
SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct
FROM raw_order_items
WHERE product_id IS NOT NULL
  AND quantity > 0
  AND unit_price >= 0
  AND discount_pct BETWEEN 0 AND 1;

INSERT INTO inventory
(
    inventory_id,
    product_id,
    store_id,
    quantity_on_hand,
    last_updated
)
SELECT
    i.inventory_id,
    i.product_id,
    i.store_id,
    i.quantity_on_hand,
    i.last_updated
FROM raw_inventory AS i
INNER JOIN products AS p
    ON i.product_id = p.product_id
INNER JOIN stores AS s
    ON i.store_id = s.store_id
WHERE i.quantity_on_hand IS NOT NULL
  AND i.quantity_on_hand >= 0;

COMMIT TRANSACTION;
