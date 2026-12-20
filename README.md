# Electronics Retail Data Warehouse

A data warehouse for electronics retail data, built from scratch with **Python, PostgreSQL and SQL** using a **Medallion architecture (Bronze → Silver → Gold)**.

Python loads the raw CSV files and orchestrates the whole pipeline. SQL cleans the data and builds a **star schema** that is ready for analysis. Automated tests (pytest) check the result.

## Table of Contents

- [Architecture](#architecture)
- [Tech Stack](#tech-stack)
- [Source Data](#source-data)
- [Project Structure](#project-structure)
- [Data Layers](#data-layers)
- [Setup](#setup)
- [Run the Pipeline](#run-the-pipeline)
- [Testing](#testing)
- [Example Queries](#example-queries)
- [Design Decisions](#design-decisions)
- [Known Limitations and Next Steps](#known-limitations-and-next-steps)

## Architecture

```text
 CSV files            BRONZE                 SILVER                  GOLD
┌──────────┐      ┌──────────────┐      ┌──────────────┐      ┌─────────────────┐
│ Datasets │ ───▶ │ raw text     │ ───▶ │ cleaned,     │ ───▶ │ star schema     │
│ (5 files)│ load │ as-is        │ SQL  │ typed,       │ SQL  │ dimensions +    │
└──────────┘ .py  │ + audit cols │      │ deduplicated │      │ fact table      │
                  └──────────────┘      └──────────────┘      └─────────────────┘
```

| Layer | What it holds | Built by |
|---|---|---|
| **Bronze** | The source data exactly as it comes, every column as `TEXT` | `load.py` (Python + pandas) |
| **Silver** | Typed, trimmed, standardized and deduplicated data with primary keys | `SQL/Silver/*/insertion.sql` |
| **Gold** | Star schema: 4 dimensions and 1 fact table, with surrogate keys and foreign keys | `SQL/Gold/*/insertion.sql` |

### Gold star schema

```text
                    dim_customers
                          │
 dim_date ─────────── fact_sales ─────────── dim_products
                          │
                     dim_stores
```

## Tech Stack

| Tool | Purpose |
|---|---|
| Python 3.11+ | CSV ingestion and pipeline orchestration |
| PostgreSQL 16+ | Warehouse database |
| pandas | Reading the CSV files |
| SQLAlchemy + psycopg2 | Database access |
| python-dotenv | Database settings from a `.env` file |
| pytest | Automated data checks |

## Source Data

| File | Description | Rows |
|---|---|---:|
| `Customers.csv` | Customer profiles and locations | 15,266 |
| `Exchange_Rates.csv` | Daily exchange rates for 5 currencies (USD, EUR, GBP, CAD, AUD) | 11,215 |
| `Products.csv` | Products, brands, categories, cost and price | 2,517 |
| `Sales.csv` | Sales order lines (2016 to Feb 2021) | 62,884 |
| `Stores.csv` | Physical stores plus the Online store (`store_key = 0`) | 67 |

## Project Structure

```text
electronics-retail-data-warehouse-py/
├── Datasets/                          source CSV files
├── SQL/
│   ├── Bronze/
│   │   └── bronze_ddl.sql             raw tables
│   ├── Silver/
│   │   ├── silver_ddl.sql             typed tables with primary keys
│   │   └── <table>/                   customers, exchange_rates, products, sales, stores
│   │       ├── data_quality_checklist.sql   exploratory checks used to design the cleaning
│   │       └── insertion.sql                cleaning and loading logic
│   └── Gold/
│       ├── gold_ddl.sql               star schema tables, keys and indexes
│       └── <table>/                   dim_customers, dim_products, dim_stores, dim_date, fact_sales
│           └── insertion.sql
├── Tests/
│   └── test_warehouse.py              automated checks (pytest)
├── database.py                        reads .env and builds the SQLAlchemy engine
├── executor.py                        runs a .sql file in one transaction
├── load.py                            CSV → Bronze
├── pipeline.py                        runs the whole pipeline (or one stage)
├── requirements.txt
└── .gitignore
```

## Data Layers

### Bronze

- Every source column is stored as `TEXT`, with no conversion at this stage.
- Two audit columns are filled by the database: `bronze_row_id` (the row's original position in the file) and `dwh_load_date`.
- `load.py` reads each CSV as raw text and:
  - validates the **column names**, so a renamed or reordered column fails loudly instead of loading into the wrong column;
  - uses `keep_default_na=False`, so values like the state code `NA` (Napoli) are not silently turned into `NULL`;
  - truncates and reloads each table in **one transaction**, so a failed load keeps the previous data;
  - checks that the number of rows loaded equals the number of rows in the file.

### Silver

Each `insertion.sql` truncates its table and reloads it. The cleaning rules are based on data profiling (see each `data_quality_checklist.sql`):

| Table | Cleaning rules |
|---|---|
| `customers` | trim text, empty values to `NULL`, all-caps city names to proper case, dates parsed as `MM/DD/YYYY`, duplicates removed with `ROW_NUMBER()` |
| `exchange_rates` | trim, currency to upper case, rate to `DECIMAL(10,4)`, dates parsed |
| `products` | prices cleaned from text like `$2,899.99` to `DECIMAL`; brand, color and model code removed from the product name (for example `Contoso 512MB MP3 Player E51 Silver` becomes `512MB MP3 Player`); duplicates removed |
| `sales` | types converted, currency to upper case, empty delivery date to `NULL` |
| `stores` | trim, empty `square_meters` to `NULL`, dates parsed |

Duplicates are removed by keeping the first row in file order (`ORDER BY bronze_row_id`), so the result is deterministic.

### Gold

| Table | Description |
|---|---|
| `gold.dim_customers` | Customers with a surrogate `customer_key` and the original `customer_id` |
| `gold.dim_products` | Products with a surrogate `product_key` and the original `product_id` |
| `gold.dim_stores` | Stores with a surrogate `store_key`, the original `store_id`, and `store_type` (`Online` or `Physical`) |
| `gold.dim_date` | One row per calendar day (2016-01-01 to 2021-12-31), with year, quarter, month, day name and weekend flag |
| `gold.fact_sales` | One row per sales order line, with foreign keys to every dimension and the measures below |

Fact table measures:

| Column | Calculation |
|---|---|
| `sales_amount_usd` | `quantity × unit_price_usd` |
| `cost_amount_usd` | `quantity × unit_cost_usd` |
| `profit_usd` | `quantity × (unit_price_usd − unit_cost_usd)` |
| `exchange_rate` | rate of the order's currency on the order date |
| `sales_amount_local` | `ROUND(quantity × unit_price_usd × exchange_rate, 2)` |
| `delivery_days` | `delivery_date − order_date` |

## Setup

**1. Create a virtual environment and install the dependencies**

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

**2. Create the database and the three schemas** (in pgAdmin or `psql`)

```sql
CREATE DATABASE electronics-retail-data-warehouse-py ENCODING 'UTF8';
```

Then, inside that database:

```sql
CREATE SCHEMA bronze;
CREATE SCHEMA silver;
CREATE SCHEMA gold;
```

**3. Create a `.env` file in the project root** (it is listed in `.gitignore`, never commit it)

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=electronics-retail-data-warehouse-py
DB_USER=your_postgres_username
DB_PASSWORD=your_postgres_password
```

**4. Check the connection**

```bash
python database.py
```

## Run the Pipeline

```bash
python pipeline.py                  # init → bronze → silver → gold
python pipeline.py --stage bronze   # or: init | silver | gold
```

| Stage | What it does |
|---|---|
| `init` | Runs the three DDL files. **Drops and recreates every table.** |
| `bronze` | Loads the CSV files into the Bronze tables |
| `silver` | Cleans and loads the Silver tables |
| `gold` | Builds the dimensions, then the fact table |

After the first run, `bronze`, `silver` and `gold` can be re-run on their own. Every layer is a full refresh.

The order matters: the Gold dimensions must be built before `fact_sales`, because the fact table looks up their surrogate keys. `pipeline.py` already runs them in the right order.

## Testing

```bash
pytest
```

`Tests/test_warehouse.py` contains 21 checks:

- row counts in Bronze and Silver;
- data-cleaning decisions (the `NA` state code, the Online store, store names, product prices, delivery dates);
- every dimension: row counts, key ranges, surrogate keys, store types, a complete calendar;
- the fact table: row count and grain, **no lost joins** (no `NULL` customer, product, store or exchange rate), delivery days, financial totals, Online store sales, and sales by year.

The expected values belong to the supplied dataset. If you change the CSV files, update them.

## Example Queries

Sales by year:

```sql
SELECT d.year, ROUND(SUM(f.sales_amount_usd), 2) AS sales_usd
FROM gold.fact_sales f
JOIN gold.dim_date d ON f.order_date_key = d.date_key
GROUP BY d.year
ORDER BY d.year;
```

Online vs physical stores:

```sql
SELECT s.store_type, COUNT(*) AS order_lines, ROUND(SUM(f.sales_amount_usd)) AS sales_usd
FROM gold.fact_sales f
JOIN gold.dim_stores s ON f.store_key = s.store_key
GROUP BY s.store_type;
```

Top 5 brands by profit:

```sql
SELECT p.brand, ROUND(SUM(f.profit_usd)) AS profit_usd
FROM gold.fact_sales f
JOIN gold.dim_products p ON f.product_key = p.product_key
GROUP BY p.brand
ORDER BY profit_usd DESC
LIMIT 5;
```

Top 5 countries by sales:

```sql
SELECT c.country, ROUND(SUM(f.sales_amount_usd)) AS sales_usd
FROM gold.fact_sales f
JOIN gold.dim_customers c ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY sales_usd DESC
LIMIT 5;
```

## Design Decisions

- **The Online store is kept.** `Stores.csv` has a row with `store_key = 0` (no square meters). 13,165 sales lines reference it, so removing it would leave those lines without a store. In Silver its empty `square_meters` becomes `NULL`, and in Gold it is labeled `store_type = 'Online'`.
- **`NULL` delivery date has a meaning.** Every physical-store sale has no delivery date (49,719 lines) and every online sale has one (13,165 lines), so `NULL` is kept instead of a fake date.
- **Surrogate keys.** Each dimension has its own key (`*_key`) and keeps the original one (`*_id`). Surrogate keys are generated with `ROW_NUMBER()` ordered by the original key, so they are stable for the same data.
- **`LEFT JOIN` in the fact table.** A missing dimension row shows up as `NULL` instead of silently removing a sales line. The tests assert that there are none.
- **`TRUNCATE ... CASCADE` on dimensions.** Rebuilding a dimension also empties `fact_sales`, because the fact's keys depend on the dimension's keys. This is why the fact table is always built last.
- **Text casing is changed only where the data needs it.** City names are converted from upper case in `customers`, but store names are left as they are, because proper-casing would turn `Washington DC` into `Washington Dc`.
- **Product names do not identify a product.** After removing brand, color and model code, different products can share a name. Use `product_id` or `product_key`.
- **Decimal types for money.** Prices and amounts use `DECIMAL`, not `FLOAT`, to avoid rounding errors.
- **Plain SQL files.** Each step is a readable `.sql` file, and `pipeline.py` only decides the order they run in.

## Known Limitations and Next Steps

- Each Silver and Gold file runs in its **own transaction**. If one fails, the layer can be left partly loaded. Combining each layer into one stored procedure would make it all-or-nothing.
- Every run is a **full refresh**. There are no incremental loads.
- Prices come from the current product table, so there is **no price history** (no slowly changing dimensions).
- Expected values in the tests are tied to this dataset.
- Possible additions: logging to a file, a CI workflow that runs the pipeline and `pytest` on a PostgreSQL container, and a BI dashboard on top of Gold.