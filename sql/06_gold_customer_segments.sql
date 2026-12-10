DROP TABLE IF EXISTS gold.customer_segments;

CREATE TABLE gold.customer_segments AS
WITH item_totals AS (
    SELECT order_id, SUM(price + freight_value) AS order_value
    FROM silver.order_items
    GROUP BY order_id
),
customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id,
        o.purchase_ts,
        i.order_value
    FROM silver.orders o
    JOIN silver.customers c ON c.customer_id = o.customer_id
    JOIN item_totals i      ON i.order_id = o.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
per_customer AS (
    SELECT
        customer_unique_id,
        COUNT(*)                       AS order_count,
        SUM(order_value)               AS total_spent,
        CAST(MIN(purchase_ts) AS date) AS first_order_date,
        CAST(MAX(purchase_ts) AS date) AS last_order_date
    FROM customer_orders
    GROUP BY customer_unique_id
),
ranked AS (
    SELECT
        *,
        NTILE(10) OVER (ORDER BY total_spent) AS spend_decile
    FROM per_customer
)
SELECT
    customer_unique_id,
    order_count,
    ROUND(total_spent, 2) AS total_spent,
    first_order_date,
    last_order_date,
    spend_decile,
    CASE
        WHEN order_count >= 2   THEN 'repeat_customer'
        WHEN spend_decile = 10  THEN 'high_spender'
        WHEN spend_decile >= 4  THEN 'regular'
        ELSE 'low_spender'
    END AS segment
FROM ranked;

ALTER TABLE gold.customer_segments ADD PRIMARY KEY (customer_unique_id);