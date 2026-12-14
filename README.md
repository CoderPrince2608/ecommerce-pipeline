# RetailFlow: E-Commerce Data Pipeline

An end-to-end batch data pipeline built on the real Olist Brazilian E-Commerce dataset (about 99,000 orders, 2016 to 2018). It cleans raw files and delivers reliable tables to the Finance, Risk, Operations and Marketing teams.

**Tools:** Python, SQL, PostgreSQL, Pandas (PySpark coming in a later stage)

## How the data flows

| Layer | What it is | Where |
|---|---|---|
| Bronze | Raw files kept exactly as received, plus source file name and load time | `data/bronze` (Parquet), `bronze` schema in PostgreSQL |
| Silver | Cleaned data: real data types, duplicates removed, bad rows rejected, primary keys | `silver` schema |
| Gold | Tables shaped for one team's question | `gold` schema |

## Gold tables: who uses them and why

| Table | Team | Question it answers |
|---|---|---|
| `daily_revenue` | Finance | How much money did we make each day? |
| `flagged_orders` | Risk | Which orders look problematic? |
| `order_status_summary` | Operations | How many orders are in each status? |
| `delivery_performance` | Operations | How fast do we deliver, and how often are we late? |
| `customer_segments` | Marketing | Who are our repeat, high-spending and low-spending customers? |

## Business rules

**Finance: daily_revenue**
- The revenue date is the day the order was placed.
- Revenue equals item prices plus freight.
- Canceled and unavailable orders are excluded.
- Items are added up per order first, to avoid counting money twice.

**Risk: flagged_orders** (each order gets the first matching reason)
- `canceled_or_unavailable`
- `no_payment_record`
- `no_items`
- `payment_mismatch` (amount paid differs from the order total by more than 1.00)

**Marketing: customer_segments**
- One row per real person (`customer_unique_id`), not per order.
- Canceled and unavailable orders are excluded.
- Segments: repeat customers first, then high, regular and low spenders by spend decile.

## Data checks

- Gold revenue total was reconciled against Silver (15,735,527.03 both ways), which proves no money was double counted.
- Row counts are compared between Bronze and Silver.
- SQL files run inside a transaction, so a failed file changes nothing.
- Every pipeline run writes a log to `logs/pipeline.log`.

## Real-world problems

### 1. Duplicate records
- Simulated: 500 exact duplicates and 5 updated versions of orders were appended to Bronze.
- Fix: Silver keeps only the latest version of each order using ROW_NUMBER() ordered by load time, and a primary key blocks duplicates.
- Proof: Bronze grew to 99,946 rows, Silver stayed at 99,441, the 5 updated orders showed their new status, and Finance revenue was unchanged.

### 2. Late-arriving data
- Simulated: all of Black Friday's orders (2017-11-24) were held back, then delivered later with a new load time.
- Problem: Finance's daily revenue was missing its biggest day (total off by 178,377.63).
- Fix: Gold groups by order date (event time), never by load time (processing time), so late rows land on their real day.
- Proof: after the late file arrived, 2017-11-24 showed 1,166 orders and 178,377.63 revenue, no 2026 dates appeared, and the total was back to 15,735,527.03.

### 3. Schema changes
- Simulated: (a) a new column was added to the orders file, (b) the `order_status` column was renamed to `status`.
- Without protection: Bronze accepted the renamed file and the pipeline failed later in Silver SQL with a confusing error.
- Fix: a schema check at ingestion. A missing required column rejects the file with a clear message and keeps the last good Bronze copy. A new column only logs a warning and is kept in Bronze. Silver selects columns by name, so extra columns are harmless.
- Proof: the renamed file was rejected and Silver stayed at 99,441 orders. The new-column file ran through, and revenue stayed at 15,735,527.03.
- Not handled yet: changes in data types (for example, a number column suddenly containing text).

## Project structure

```
ecommerce-pipeline/
├── data/raw/        original Olist CSV files (not on GitHub)
├── data/bronze/     raw copies in Parquet (not on GitHub)
├── src/             Python scripts
├── sql/             SQL files, run in numbered order
├── logs/            pipeline run logs (not on GitHub)
└── README.md
```

## How to run

1. Install Python 3.12 and PostgreSQL, then create a database named `ecommerce`.
2. Download the Olist dataset from Kaggle and put the 9 CSV files in `data/raw/`.
3. Create a `.env` file in the main folder with `PG_HOST`, `PG_PORT`, `PG_USER`, `PG_PASSWORD` and `PG_DB`.
4. Set up the environment:
   ```
   py -3.12 -m venv venv
   venv\Scripts\activate
   pip install pandas sqlalchemy psycopg2-binary pyarrow python-dotenv
   ```
5. Run the pipeline:
   ```
   python src/run_sql.py sql/00_create_schemas.sql
   python src/ingest_bronze.py
   python src/load_bronze_to_pg.py
   python src/run_pipeline.py
   ```

## Project status

- [x] Setup and data exploration
- [x] Bronze layer
- [x] Silver layer (orders, customers, order items, payments)
- [x] Gold: Finance, Risk, Operations
- [x] Gold: Marketing
- [x] Problem 1: duplicate records
- [x] Problem 2: late-arriving files
- [x] Problem 3: schema changes
- [ ] Problem 4: failure recovery
- [ ] Problem 5: reprocessing
- [ ] Data quality checks
- [ ] Architecture diagram

## What I learned

I learned that joining orders to items directly can count money twice, so I add up items per order first.

I learned to run SQL inside a transaction, so that if a file fails halfway, nothing is changed in the database.