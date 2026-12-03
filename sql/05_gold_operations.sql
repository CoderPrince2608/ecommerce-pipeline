-- ===== Table A: orders per status =====
DROP TABLE IF EXISTS gold.order_status_summary;

CREATE TABLE gold.order_status_summary AS
SELECT
    order_status,
    COUNT(*) AS total_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM silver.orders
GROUP BY order_status;

ALTER TABLE gold.order_status_summary ADD PRIMARY KEY (order_status);


-- ===== Table B: delivery speed and lateness per month =====
DROP TABLE IF EXISTS gold.delivery_performance;

CREATE TABLE gold.delivery_performance AS
SELECT
    CAST(DATE_TRUNC('month', purchase_ts) AS date) AS order_month,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(EXTRACT(EPOCH FROM (delivered_to_customer_ts - purchase_ts)) / 86400.0), 1)
        AS avg_delivery_days,
    SUM(CASE WHEN delivered_to_customer_ts > estimated_delivery_ts THEN 1 ELSE 0 END)
        AS late_orders,
    ROUND(100.0 * SUM(CASE WHEN delivered_to_customer_ts > estimated_delivery_ts THEN 1 ELSE 0 END)
          / COUNT(*), 1) AS late_pct
FROM silver.orders
WHERE order_status = 'delivered'
  AND delivered_to_customer_ts IS NOT NULL
GROUP BY DATE_TRUNC('month', purchase_ts);

ALTER TABLE gold.delivery_performance ADD PRIMARY KEY (order_month);