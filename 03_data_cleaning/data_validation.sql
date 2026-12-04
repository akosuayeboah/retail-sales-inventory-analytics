-- Retail Sales and Inventory Analytics
-- 03 - Data profiling and validation
-- Microsoft SQL Server / T-SQL

-- Run after importing raw tables; final-table foreign key checks require loaded parents.
USE RetailAnalyticsDB;
GO

select * from raw_inventory
select count(*) as totalcustomers  from raw_customers
select count(*) as totalproducts  from raw_products
select count(*) as totalorders from raw_orders

select 
customer_id,count(*) as numberofrecords
from raw_customers
group by customer_id
having count(*)>1

select * from raw_customers
where customer_id = 50016

select * from raw_customers where email is null
select * from raw_customers where state is null
SELECT DISTINCT state
FROM raw_customers
ORDER BY state;

SELECT
    customer_id,
    customer_name,
    email
FROM raw_customers
WHERE
    customer_name <> TRIM(customer_name)
    OR email <> TRIM(email);

	select email, count(*) as numerofrecords
	from raw_customers
	where email is not null
	group by email
	having count(*) > 1

	select * from raw_customers
	where email
	in(select email
	from raw_customers
	where email is not null
	group by email
	having count(*) >1)
	order by email

	select 
	LOWER(email) as email,
	count(*) as numberofrecords
	from raw_customers
	where email is not null
	group by lower(email)
	having count(*)>1

SELECT
    product_id,
    COUNT(*) AS NumberOfRecords
FROM raw_products
GROUP BY product_id
HAVING COUNT(*) > 1;
-- Check for missing product information
SELECT *
FROM raw_products
WHERE product_name IS NULL
   OR category IS NULL
   OR unit_price IS NULL
   OR reorder_level IS NULL
   OR supplier_id IS NULL;

SELECT *
FROM raw_products
WHERE unit_price <= 0;
-- reorder level should not be negative.
SELECT *
FROM raw_products
WHERE reorder_level < 0;

SELECT
    category,
    COUNT(*) AS ProductCount
FROM raw_products
GROUP BY category
ORDER BY category;

SELECT
    product_id,
    product_name
FROM raw_products
WHERE product_name <> TRIM(product_name);

SELECT *
FROM raw_products
WHERE sku IS NULL
   OR TRIM(sku) = '';

SELECT
    sku,
    COUNT(*) AS NumberOfRecords
FROM raw_products
GROUP BY sku
HAVING COUNT(*) > 1;
-- We need to make sure every supplier ID in the raw product data actually exists in the supplier table.
SELECT DISTINCT
    p.supplier_id
FROM raw_products p
LEFT JOIN raw_suppliers s
    ON p.supplier_id = s.supplier_id
WHERE s.supplier_id IS NULL;

SELECT
    supplier_id,
    COUNT(*) AS NumberOfRecords
FROM raw_suppliers
GROUP BY supplier_id
HAVING COUNT(*) > 1;
-- Check for missing supplier information
SELECT *
FROM raw_suppliers
WHERE supplier_name IS NULL
   OR supplier_state IS NULL;

SELECT DISTINCT
    supplier_state
FROM raw_suppliers
ORDER BY supplier_state;

SELECT
    store_id,
    COUNT(*) AS NumberOfRecords
FROM raw_stores
GROUP BY store_id
HAVING COUNT(*) > 1;
-- Check for missing store information
select * 
from raw_stores
where store_name is null
or state is null;

select distinct 
state
from raw_stores
order by state

SELECT
    store_id,
    store_name
FROM raw_stores
WHERE store_name <> TRIM(store_name);

select 
order_id,
count(*) as numofrecords
from raw_orders
group by order_id
having count(*)>1
-- Check for missing order dates
select *
from raw_orders
where order_date is null
-- Check the order status values
select order_status,
count(*) as ordercount
from raw_orders
group by order_status
order by order_status
-- Check for missing store IDs
select * from raw_orders
where store_id is null
-- Check that every store_id actually exists
select distinct
o.store_id
from raw_orders o
left join stores s 
on o.store_id = s.store_id
where s.store_id is null
-- Check customer IDs
SELECT COUNT(*) AS MissingCustomerIDs
FROM raw_orders
WHERE customer_id IS NULL;
-- Check the non-NULL customer IDs
SELECT DISTINCT
    o.customer_id
FROM raw_orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.customer_id IS NOT NULL
  AND c.customer_id IS NULL;
-- Check the order dates
  SELECT
    MIN(order_date) AS EarliestOrderDate,
    MAX(order_date) AS LatestOrderDate
FROM raw_orders;

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'raw_orders'
  AND COLUMN_NAME = 'order_date';

SELECT
    order_item_id,
    COUNT(*) AS NumberOfRecords
FROM raw_order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;
-- Check for missing required values
SELECT *
FROM raw_order_items
WHERE order_id IS NULL
   OR product_id IS NULL
   OR quantity IS NULL
   OR unit_price IS NULL
   OR discount_pct IS NULL;
-- Let's now check for invalid quantities
   SELECT *
FROM raw_order_items
WHERE quantity <= 0;
-- Check for negative unit prices
SELECT *
FROM raw_order_items
WHERE unit_price < 0;
-- Check the discount percentages
SELECT *
FROM raw_order_items
WHERE discount_pct < 0
   OR discount_pct > 1;
-- Check whether all order_id values are valid

   SELECT DISTINCT
    oi.order_id
FROM raw_order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;
-- Check product IDs
SELECT DISTINCT
    oi.product_id
FROM raw_order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE oi.product_id IS NOT NULL
  AND p.product_id IS NULL;
-- Check the discount values
  SELECT
    MIN(discount_pct) AS MinimumDiscount,
    MAX(discount_pct) AS MaximumDiscount
FROM raw_order_items;
-- See how many different discount values exist
SELECT
    discount_pct,
    COUNT(*) AS NumberOfRecords
FROM raw_order_items
GROUP BY discount_pct
ORDER BY discount_pct;
SELECT *
FROM raw_order_items
WHERE discount_pct > 1;
-- Identify all problematic order items
SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    discount_pct
FROM raw_order_items
WHERE product_id IS NULL
   OR quantity <= 0
   OR unit_price < 0
   OR discount_pct < 0
   OR discount_pct > 1;
-- Preview the clean records
   SELECT COUNT(*) AS ValidOrderItems
FROM raw_order_items
WHERE product_id IS NOT NULL
  AND quantity > 0
  AND unit_price >= 0
  AND discount_pct BETWEEN 0 AND 1;

SELECT
    inventory_id,
    COUNT(*) AS NumberOfRecords
FROM raw_inventory
GROUP BY inventory_id
HAVING COUNT(*) > 1;
-- Check for missing inventory information
SELECT *
FROM raw_inventory
WHERE product_id IS NULL
   OR store_id IS NULL
   OR quantity_on_hand IS NULL
   OR last_updated IS NULL;
-- Check for negative inventory quantities
SELECT *
FROM raw_inventory
WHERE quantity_on_hand < 0;
-- Check for invalid store IDs
SELECT
    i.inventory_id,
    i.store_id
FROM raw_inventory AS i
LEFT JOIN stores AS s
    ON i.store_id = s.store_id
WHERE s.store_id IS NULL;
-- check the other foreign key: product_id.
SELECT
    i.inventory_id,
    i.product_id
FROM raw_inventory AS i
LEFT JOIN products AS p
    ON i.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Final row counts (run after data_cleaning.sql)
SELECT 'suppliers' AS table_name, COUNT(*) AS row_count FROM suppliers
UNION ALL
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'stores' AS table_name, COUNT(*) AS row_count FROM stores
UNION ALL
SELECT 'products' AS table_name, COUNT(*) AS row_count FROM products
UNION ALL
SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_items' AS table_name, COUNT(*) AS row_count FROM order_items
UNION ALL
SELECT 'inventory' AS table_name, COUNT(*) AS row_count FROM inventory;

SELECT *
FROM order_items
WHERE product_id IS NULL
   OR quantity <= 0
   OR unit_price < 0
   OR discount_pct NOT BETWEEN 0 AND 1;;

SELECT *
FROM inventory
WHERE quantity_on_hand IS NULL
   OR quantity_on_hand < 0;;
