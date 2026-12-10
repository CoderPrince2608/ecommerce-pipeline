-- 1) 500 exact duplicates: the same delivered orders, delivered again later
INSERT INTO bronze.orders (
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date,
    _source_file, _ingested_at
)
SELECT
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date,
    'simulated_duplicate_file.csv',
    to_char(now(), 'YYYY-MM-DD"T"HH24:MI:SS')
FROM bronze.orders
WHERE order_status = 'delivered'
LIMIT 500;

-- 2) 5 updated versions: orders that were "shipped" are now "delivered"
INSERT INTO bronze.orders (
    order_id, customer_id, order_status, order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_delivered_customer_date, order_estimated_delivery_date,
    _source_file, _ingested_at
)
SELECT
    order_id, customer_id, 'delivered', order_purchase_timestamp,
    order_approved_at, order_delivered_carrier_date,
    order_estimated_delivery_date,
    order_estimated_delivery_date,
    'simulated_update_file.csv',
    to_char(now() + interval '1 minute', 'YYYY-MM-DD"T"HH24:MI:SS')
FROM bronze.orders
WHERE order_status = 'shipped'
LIMIT 5;