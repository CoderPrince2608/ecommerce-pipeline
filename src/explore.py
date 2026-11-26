import pandas as pd

orders = pd.read_csv("data/raw/olist_orders_dataset.csv")

print(orders.shape)
print(orders.head())
print(orders["order_status"].value_counts())
print("Duplicate order_ids:", orders["order_id"].duplicated().sum())