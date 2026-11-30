DROP TABLE IF EXISTS silver.orders;

CREATE TABLE silver.orders AS
WITH ranked AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        CAST(NULLIF(order_purchase_timestamp, '') AS timestamp)      AS purchase_ts,
        CAST(NULLIF(order_approved_at, '') AS timestamp)             AS approved_ts,
        CAST(NULLIF(order_delivered_carrier_date, '') AS timestamp)  AS delivered_to_carrier_ts,
        CAST(NULLIF(order_delivered_customer_date, '') AS timestamp) AS delivered_to_customer_ts,
        CAST(NULLIF(order_estimated_delivery_date, '') AS timestamp) AS estimated_delivery_ts,
        _ingested_at,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY _ingested_at DESC
        ) AS rn
    FROM bronze.orders
    WHERE order_id IS NOT NULL
      AND customer_id IS NOT NULL
      AND order_status IS NOT NULL
)
SELECT
    order_id,
    customer_id,
    order_status,
    purchase_ts,
    approved_ts,
    delivered_to_carrier_ts,
    delivered_to_customer_ts,
    estimated_delivery_ts,
    _ingested_at
FROM ranked
WHERE rn = 1;

ALTER TABLE silver.orders ADD PRIMARY KEY (order_id);