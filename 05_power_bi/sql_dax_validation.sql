-- Retail Sales & Inventory Analytics | SQL / DAX reconciliation
-- Select the project database before running. Portfolio name shown below.
-- Existing installations may use RetailAnalticsDB instead.
USE RetailAnalyticsDB;
GO
-- Reporting cutoff for MTD and YTD; other metrics cover all loaded dates.
DECLARE @ReportDate DATE = '2025-12-31';

-- Order counts (including completed orders without line items).
SELECT COUNT(*) AS total_orders,
       COUNT(CASE WHEN order_status = 'Completed' THEN 1 END) AS completed_orders
FROM dbo.orders;

-- Revenue, units and AOV use completed orders with valid line items.
SELECT
    CAST(
        SUM(I.quantity * I.unit_price * (1 - I.discount_pct))
        AS DECIMAL(18,2)
    ) AS total_revenue
FROM orders AS O
JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE O.order_status = 'Completed';

SELECT SUM(I.quantity) AS total_units_sold
FROM orders AS O
JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE O.order_status = 'Completed';

SELECT
    CAST(
        SUM(I.quantity * I.unit_price * (1 - I.discount_pct))
        / NULLIF(COUNT(DISTINCT O.order_id), 0)
        AS DECIMAL(18,2)
    ) AS average_order_value
FROM orders AS O
JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE O.order_status = 'Completed';

SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM customers;

SELECT SUM(quantity_on_hand) AS total_inventory
FROM inventory;

SELECT
    COUNT(DISTINCT I.product_id) AS low_stock_products
FROM inventory AS I
INNER JOIN products AS P
    ON I.product_id = P.product_id
WHERE I.quantity_on_hand < P.reorder_level;



SELECT
    CAST(
        SUM(I.quantity * I.unit_price * (1 - I.discount_pct))
        AS DECIMAL(18,2)
    ) AS mtd_revenue
FROM orders AS O
INNER JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE O.order_status = 'Completed'
AND O.order_date >= DATEFROMPARTS(
    YEAR(@ReportDate),
    MONTH(@ReportDate),
    1
)
AND O.order_date <= @ReportDate;



SELECT
    CAST(
        SUM(I.quantity * I.unit_price * (1 - I.discount_pct))
        AS DECIMAL(18,2)
    ) AS ytd_revenue
FROM orders AS O
INNER JOIN order_items AS I
    ON O.order_id = I.order_id
WHERE O.order_status = 'Completed'
AND O.order_date >= DATEFROMPARTS(
    YEAR(@ReportDate), 1, 1
)
AND O.order_date <= @ReportDate;


-- LAG compares the previous available month; missing months are not filled.
;WITH MonthlyRevenue AS
(
    SELECT
        YEAR(O.order_date) AS sales_year,
        MONTH(O.order_date) AS sales_month,
        SUM(I.quantity * I.unit_price *
            (1 - I.discount_pct)) AS monthly_revenue
    FROM orders AS O
    INNER JOIN order_items AS I
        ON O.order_id = I.order_id
    WHERE O.order_status = 'Completed'
    GROUP BY
        YEAR(O.order_date),
        MONTH(O.order_date)
),
PreviousRevenue AS
(
    SELECT *,
        LAG(monthly_revenue) OVER(
            ORDER BY sales_year, sales_month
        ) AS previous_month_revenue
    FROM MonthlyRevenue
)
SELECT
    sales_year,
    sales_month,
    CAST(monthly_revenue AS DECIMAL(18,2))
        AS monthly_revenue,
    CAST(previous_month_revenue AS DECIMAL(18,2))
        AS previous_month_revenue,
    CAST(
        (monthly_revenue - previous_month_revenue)
        * 100.0 / NULLIF(previous_month_revenue, 0)
        AS DECIMAL(18,2)
    ) AS mom_growth_pct
FROM PreviousRevenue
ORDER BY sales_year, sales_month;

-- Revenue by category (completed exercise, adapted from business analysis).
SELECT P.category,
       CAST(SUM(I.quantity * I.unit_price * (1 - I.discount_pct)) AS DECIMAL(18,2)) AS total_revenue
FROM dbo.products AS P
JOIN dbo.order_items AS I ON P.product_id = I.product_id
JOIN dbo.orders AS O ON I.order_id = O.order_id
WHERE O.order_status = 'Completed'
GROUP BY P.category
ORDER BY total_revenue DESC;
