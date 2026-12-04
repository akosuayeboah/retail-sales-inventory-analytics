-- Retail Sales & Inventory Analytics | SQL Server
-- Run in the project database after data loading. Read-only queries.

-- 10. Product revenue rank within category
WITH ProductRevenue AS
(
    SELECT
        P.product_id,
        P.category,
        P.product_name,

        CAST(
            SUM(I.quantity * I.unit_price * (1 - I.discount_pct))
            AS DECIMAL(18,2)
        ) AS total_revenue

    FROM order_items AS I

    INNER JOIN orders AS O
        ON I.order_id = O.order_id

    INNER JOIN products AS P
        ON I.product_id = P.product_id

    WHERE O.order_status = 'Completed'

    GROUP BY
        P.product_id,
        P.product_name,
        P.category
)
SELECT
    category,
    product_name,
    total_revenue,

    RANK() OVER (
        PARTITION BY category
        ORDER BY total_revenue DESC
    ) AS revenue_rank

FROM ProductRevenue

ORDER BY category, revenue_rank;
