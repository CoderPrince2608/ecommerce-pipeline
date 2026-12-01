DROP TABLE IF EXISTS gold.daily_revenue;

CREATE TABLE gold.daily_revenue AS
WITH item_totals AS (
    -- one row per order: total item price and freight
    SELECT
        order_id,
        SUM(price)         AS items_value,
        SUM(freight_value) AS freight_value
    FROM silver.order_items
    GROUP BY order_id
),
valid_orders AS (
    -- real sales only, with the order date
    SELECT
        order_id,
        CAST(purchase_ts AS date) AS order_date
    FROM silver.orders
    WHERE order_status NOT IN ('canceled', 'unavailable')
)
SELECT
    v.order_date,
    COUNT(*)                                        AS total_orders,
    SUM(i.items_value)                              AS items_revenue,
    SUM(i.freight_value)                            AS freight_revenue,
    SUM(i.items_value + i.freight_value)            AS total_revenue,
    ROUND(AVG(i.items_value + i.freight_value), 2)  AS avg_order_value
FROM valid_orders v
JOIN item_totals i ON i.order_id = v.order_id
GROUP BY v.order_date;

ALTER TABLE gold.daily_revenue ADD PRIMARY KEY (order_date);