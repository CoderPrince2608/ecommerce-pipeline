# RetailFlow: E-Commerce Data Pipeline

An end-to-end batch data pipeline built on the real Olist Brazilian E-Commerce dataset (about 99,000 orders, 2016 to 2018). It cleans raw files and delivers reliable tables to the Finance, Risk and Operations teams.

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

## Data checks

- Gold revenue total was reconciled against Silver (15,735,527.03 both ways), which proves no money was double counted.
- Row counts are compared between Bronze and Silver.
- Every pipeline run writes a log to `logs/pipeline.log`.

## Project status

- [x] Setup and data exploration
- [x] Bronze layer
- [x] Silver layer (orders, customers, order items, payments)
- [x] Gold: Finance, Risk, Operations
- [ ] Gold: Marketing
- [ ] Real-world problems: late files, schema changes, duplicates, failure recovery, reprocessing
- [ ] Data quality checks
- [ ] Architecture diagram

## What I learned

I learned that joining orders to items directly can count money twice, so I add up items per order first.