from pathlib import Path

import pandas as pd

df = pd.read_csv("data/raw/olist_orders_dataset.csv", dtype=str)

# Scenario A: a NEW column appears in the source file
folder_a = Path("data/test_new_column")
folder_a.mkdir(parents=True, exist_ok=True)
df_a = df.copy()
df_a["order_channel"] = "web"
df_a.to_csv(folder_a / "olist_orders_dataset.csv", index=False)

# Scenario B: a column is RENAMED (order_status becomes status)
folder_b = Path("data/test_renamed_column")
folder_b.mkdir(parents=True, exist_ok=True)
df_b = df.rename(columns={"order_status": "status"})
df_b.to_csv(folder_b / "olist_orders_dataset.csv", index=False)

print("Created data/test_new_column and data/test_renamed_column")