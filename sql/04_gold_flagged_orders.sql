DROP TABLE IF EXISTS gold.flagged_orders;

CREATE TABLE gold.flagged_orders AS
WITH item_totals AS (
    SELECT order_id, SUM(price + freight_value) AS items_total
    FROM silver.order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT order_id, SUM(payment_value) AS paid_total
    FROM silver.order_payments
    GROUP BY order_id
),
combined AS (
    SELECT
        o.order_id,
        o.customer_id,
        o.order_status,
        CAST(o.purchase_ts AS date) AS order_date,
        i.items_total,
        p.paid_total
    FROM silver.orders o
    LEFT JOIN item_totals i    ON i.order_id = o.order_id
    LEFT JOIN payment_totals p ON p.order_id = o.order_id
),
flagged AS (
    SELECT
        *,
        CASE
            WHEN order_status IN ('canceled', 'unavailable') THEN 'canceled_or_unavailable'
            WHEN paid_total IS NULL THEN 'no_payment_record'
            WHEN items_total IS NULL THEN 'no_items'
            WHEN ABS(paid_total - items_total) > 1.00 THEN 'payment_mismatch'
        END AS risk_reason
    FROM combined
)
SELECT
    order_id, customer_id, order_status, order_date,
    items_total, paid_total, risk_reason
FROM flagged
WHERE risk_reason IS NOT NULL;

ALTER TABLE gold.flagged_orders ADD PRIMARY KEY (order_id);