# Columns each table MUST have. If any is missing, the file is rejected.
REQUIRED_COLUMNS = {
    "olist_orders_dataset": {
        "order_id", "customer_id", "order_status",
        "order_purchase_timestamp", "order_approved_at",
        "order_delivered_carrier_date", "order_delivered_customer_date",
        "order_estimated_delivery_date",
    },
    "olist_customers_dataset": {
        "customer_id", "customer_unique_id", "customer_zip_code_prefix",
        "customer_city", "customer_state",
    },
    "olist_order_items_dataset": {
        "order_id", "order_item_id", "product_id", "seller_id",
        "shipping_limit_date", "price", "freight_value",
    },
    "olist_order_payments_dataset": {
        "order_id", "payment_sequential", "payment_type",
        "payment_installments", "payment_value",
    },
}


def check_schema(table_name, columns):
    """Compare a file's columns with what we expect. Return (missing, extra)."""
    required = REQUIRED_COLUMNS.get(table_name)
    if required is None:
        return set(), set()  # a table we have no rules for: skip the check
    found = set(columns)
    return required - found, found - required