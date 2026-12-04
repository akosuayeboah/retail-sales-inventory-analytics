-- Retail Sales and Inventory Analytics
-- 01 - Database creation (fresh database only)
-- Microsoft SQL Server / T-SQL

CREATE DATABASE RetailAnalyticsDB;
GO
USE RetailAnalyticsDB;
GO

CREATE TABLE suppliers
(
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(100),
    supplier_state VARCHAR(2)
);

CREATE TABLE products
(
    product_id INT PRIMARY KEY,
    sku VARCHAR(20),
    product_name VARCHAR(100),
    category VARCHAR(50),
    unit_price DECIMAL(10,2),
    reorder_level INT,
    supplier_id INT,

    FOREIGN KEY (supplier_id)
        REFERENCES suppliers(supplier_id)
);

CREATE TABLE stores
(
 store_id int primary key,
 store_name varchar(100),
 store_state varchar (2)
)

CREATE TABLE customers
(
customer_id int primary key,
customer_name varchar(100),
email varchar(100),
state varchar (2)
)

CREATE TABLE orders
(
order_id int primary key,
order_date date,
order_status varchar(20),
store_id int,
customer_id int,


    FOREIGN KEY(customer_id)
       REFERENCES customers(customer_id),

    FOREIGN KEY(store_id)
      REFERENCES stores(store_id)
)

CREATE TABLE order_items
(
order_item_id int primary key,
order_id int,
product_id int,
quantity int,
unit_price decimal(10,2),
discount_pct decimal(5,2),

FOREIGN KEY (product_id)
REFERENCES products(product_id),

FOREIGN KEY (order_id)
REFERENCES orders(order_id)

)

CREATE TABLE inventory
(
inventory_id int primary key,
product_id int,
store_id int,
quantity_on_hand int,
last_updated date,

FOREIGN KEY (product_id)
REFERENCES products(product_id),

FOREIGN KEY (store_id)
REFERENCES stores(store_id)
)

GO
