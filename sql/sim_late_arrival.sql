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
    'late_file_2017-11-24.csv',
    to_char(now(), 'YYYY-MM-DD"T"HH24:MI:SS')
FROM bronze.orders_held;