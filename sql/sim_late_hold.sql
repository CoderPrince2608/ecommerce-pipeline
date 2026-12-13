-- Put Black Friday's orders in a waiting area, as if the file hasn't arrived
DROP TABLE IF EXISTS bronze.orders_held;

CREATE TABLE bronze.orders_held AS
SELECT *
FROM bronze.orders
WHERE order_purchase_timestamp LIKE '2017-11-24%';

DELETE FROM bronze.orders
WHERE order_purchase_timestamp LIKE '2017-11-24%';