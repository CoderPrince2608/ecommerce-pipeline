-- ============ silver.customers ============
DROP TABLE IF EXISTS silver.customers;

CREATE TABLE silver.customers AS
WITH ranked AS (
    SELECT
        customer_id,
        customer_unique_id,
        customer_zip_code_prefix        AS zip_code_prefix,
        INITCAP(TRIM(customer_city))    AS city,
        UPPER(TRIM(customer_state))     AS state,
        _ingested_at,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY _ingested_at DESC
        ) AS rn
    FROM bronze.customers
    WHERE customer_id IS NOT NULL
      AND customer_unique_id IS NOT NULL
)
SELECT customer_id, customer_unique_id, zip_code_prefix, city, state, _ingested_at
FROM ranked
WHERE rn = 1;

ALTER TABLE silver.customers ADD PRIMARY KEY (customer_id);


-- ============ silver.order_items ============
DROP TABLE IF EXISTS silver.order_items;

CREATE TABLE silver.order_items AS
WITH typed AS (
    SELECT
        order_id,
        CAST(order_item_id AS integer)                           AS order_item_id,
        product_id,
        seller_id,
        CAST(NULLIF(shipping_limit_date, '') AS timestamp)       AS shipping_limit_ts,
        CAST(NULLIF(price, '') AS numeric(10,2))                 AS price,
        CAST(NULLIF(freight_value, '') AS numeric(10,2))         AS freight_value,
        _ingested_at
    FROM bronze.order_items
    WHERE order_id IS NOT NULL
      AND order_item_id IS NOT NULL
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, order_item_id
            ORDER BY _ingested_at DESC
        ) AS rn
    FROM typed
    WHERE price >= 0
      AND freight_value >= 0
)
SELECT order_id, order_item_id, product_id, seller_id,
       shipping_limit_ts, price, freight_value, _ingested_at
FROM ranked
WHERE rn = 1;

ALTER TABLE silver.order_items ADD PRIMARY KEY (order_id, order_item_id);


-- ============ silver.order_payments ============
DROP TABLE IF EXISTS silver.order_payments;

CREATE TABLE silver.order_payments AS
WITH typed AS (
    SELECT
        order_id,
        CAST(payment_sequential AS integer)                      AS payment_sequential,
        payment_type,
        CAST(NULLIF(payment_installments, '') AS integer)        AS payment_installments,
        CAST(NULLIF(payment_value, '') AS numeric(10,2))         AS payment_value,
        _ingested_at
    FROM bronze.order_payments
    WHERE order_id IS NOT NULL
      AND payment_sequential IS NOT NULL
),
ranked AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY order_id, payment_sequential
            ORDER BY _ingested_at DESC
        ) AS rn
    FROM typed
    WHERE payment_value >= 0
)
SELECT order_id, payment_sequential, payment_type,
       payment_installments, payment_value, _ingested_at
FROM ranked
WHERE rn = 1;

ALTER TABLE silver.order_payments ADD PRIMARY KEY (order_id, payment_sequential);