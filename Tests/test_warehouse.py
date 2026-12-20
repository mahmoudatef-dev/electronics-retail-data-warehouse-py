import sys
from pathlib import Path
import pytest
from sqlalchemy import text


sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from database import get_engine


@pytest.fixture(scope="module")
def engine():
    return get_engine()


def scalar(engine, sql):
    """Run a query and return its single value."""
    with engine.connect() as conn:
        return conn.execute(text(sql)).scalar_one()


def rows(engine, sql):
    """Run a query and return all rows."""
    with engine.connect() as conn:
        return conn.execute(text(sql)).all()


#  Bronze / Silver
@pytest.mark.parametrize(
    "table, expected",
    [
        ("customers", 15266),
        ("exchange_rates", 11215),
        ("products", 2517),
        ("sales", 62884),
        ("stores", 67),
    ],
)
def test_row_counts_bronze_and_silver(engine, table, expected):
    assert scalar(engine, f"SELECT count(*) FROM bronze.{table}") == expected
    assert scalar(engine, f"SELECT count(*) FROM silver.{table}") == expected


def test_bronze_keeps_na_state_code(engine):
    # 'NA' (Napoli) must not be read as a missing value
    sql = "SELECT count(*) FROM bronze.customers WHERE country = 'Italy' AND state_code = 'NA'"
    assert scalar(engine, sql) == 10


def test_silver_keeps_online_store(engine):
    result = rows(engine, "SELECT country, state, square_meters FROM silver.stores WHERE store_key = 0")
    assert result == [("Online", "Online", None)]


def test_silver_store_names_are_not_broken(engine):
    result = rows(engine, "SELECT state FROM silver.stores WHERE store_key IN (8, 40, 64) ORDER BY store_key")
    assert [r[0] for r in result] == [
        "Newfoundland and Labrador",
        "Dungannon and South Tyrone",
        "Washington DC",
    ]


def test_silver_prices_are_clean_numbers(engine):
    row = rows(
        engine,
        "SELECT MIN(unit_cost_usd), MAX(unit_cost_usd), MIN(unit_price_usd), MAX(unit_price_usd) FROM silver.products",
    )[0]
    assert tuple(float(v) for v in row) == (0.48, 1060.22, 0.95, 3199.99)


def test_silver_delivery_date_is_null_for_physical_stores(engine):
    # delivery date exists only for online sales
    sql = "SELECT count(*) FROM silver.sales WHERE (store_key = 0) = (delivery_date IS NULL)"
    assert scalar(engine, sql) == 0


# dimensions
def test_dim_customers(engine):
    assert rows(
        engine,
        "SELECT count(*), count(DISTINCT customer_id), MIN(customer_key), MAX(customer_key) FROM gold.dim_customers",
    ) == [(15266, 15266, 1, 15266)]

    # surrogate key 1 is the original customer 301
    assert rows(engine, "SELECT customer_id FROM gold.dim_customers WHERE customer_key = 1") == [(301,)]

    sql = "SELECT count(*) FROM gold.dim_customers WHERE country = 'Italy' AND state_code = 'NA'"
    assert scalar(engine, sql) == 10


def test_dim_products(engine):
    assert rows(
        engine,
        "SELECT count(*), count(DISTINCT product_id), MIN(product_key), MAX(product_key) FROM gold.dim_products",
    ) == [(2517, 2517, 1, 2517)]

    assert scalar(engine, "SELECT product_name FROM gold.dim_products WHERE product_id = 1") == "512MB MP3 Player"
    assert scalar(engine, "SELECT count(*) FROM gold.dim_products WHERE unit_cost_usd > unit_price_usd") == 0


def test_dim_stores(engine):
    assert rows(
        engine,
        "SELECT count(*), count(DISTINCT store_id), MIN(store_key), MAX(store_key) FROM gold.dim_stores",
    ) == [(67, 67, 1, 67)]

    assert dict(rows(engine, "SELECT store_type, count(*) FROM gold.dim_stores GROUP BY store_type")) == {
        "Online": 1,
        "Physical": 66,
    }
    assert scalar(engine, "SELECT store_type FROM gold.dim_stores WHERE store_id = 0") == "Online"


def test_dim_date(engine):
    row = rows(engine, "SELECT count(*), MIN(full_date), MAX(full_date) FROM gold.dim_date")[0]
    assert (row[0], str(row[1]), str(row[2])) == (2192, "2016-01-01", "2021-12-31")

    # every calendar day exists exactly once
    assert scalar(engine, "SELECT (MAX(full_date) - MIN(full_date) + 1) - count(*) FROM gold.dim_date") == 0

    assert scalar(engine, "SELECT count(*) FROM gold.dim_date WHERE is_weekend") == 626
    assert scalar(engine, "SELECT day_name FROM gold.dim_date WHERE date_key = 20160101") == "Friday"


# fact_sales
def test_fact_sales_rows_and_grain(engine):
    assert scalar(engine, "SELECT count(*) FROM gold.fact_sales") == 62884
    assert scalar(engine, "SELECT count(DISTINCT order_number) FROM gold.fact_sales") == 26326

    sql = """
        SELECT count(*) FROM (
            SELECT 1 FROM gold.fact_sales GROUP BY order_number, line_item HAVING count(*) > 1
        ) t
    """
    assert scalar(engine, sql) == 0


def test_fact_sales_no_lost_joins(engine):
    row = rows(
        engine,
        """
        SELECT
            count(*) FILTER (WHERE customer_key  IS NULL),
            count(*) FILTER (WHERE product_key   IS NULL),
            count(*) FILTER (WHERE store_key     IS NULL),
            count(*) FILTER (WHERE exchange_rate IS NULL)
        FROM gold.fact_sales
        """,
    )[0]
    assert tuple(row) == (0, 0, 0, 0)


def test_fact_sales_delivery_days(engine):
    row = rows(
        engine,
        "SELECT count(*) FILTER (WHERE delivery_days IS NULL), MIN(delivery_days), MAX(delivery_days) FROM gold.fact_sales",
    )[0]
    assert tuple(row) == (49719, 1, 17)


def test_fact_sales_totals(engine):
    sales, cost, profit, local = rows(
        engine,
        "SELECT SUM(sales_amount_usd), SUM(cost_amount_usd), SUM(profit_usd), SUM(sales_amount_local) FROM gold.fact_sales",
    )[0]

    assert float(sales) == pytest.approx(55_755_479.59, abs=1)
    assert float(cost) == pytest.approx(23_092_791.21, abs=1)
    assert float(profit) == pytest.approx(32_662_688.38, abs=1)
    assert float(local) == pytest.approx(55_349_466.10, abs=5)

    # profit = sales - cost
    assert float(sales) - float(cost) == pytest.approx(float(profit), abs=0.01)


def test_fact_sales_online_store(engine):
    lines, total = rows(
        engine,
        """
        SELECT count(*), SUM(f.sales_amount_usd)
        FROM gold.fact_sales f
        JOIN gold.dim_stores s ON f.store_key = s.store_key
        WHERE s.store_type = 'Online'
        """,
    )[0]

    assert lines == 13165
    assert float(total) == pytest.approx(11_404_324.63, abs=1)


def test_fact_sales_usd_local_amount_equals_usd_amount(engine):
    sql = "SELECT count(*) FROM gold.fact_sales WHERE currency_code = 'USD' AND sales_amount_local <> sales_amount_usd"
    assert scalar(engine, sql) == 0


def test_fact_sales_by_year(engine):
    result = rows(
        engine,
        """
        SELECT d.year, ROUND(SUM(f.sales_amount_usd) / 1000000, 2)
        FROM gold.fact_sales f
        JOIN gold.dim_date d ON f.order_date_key = d.date_key
        GROUP BY d.year
        ORDER BY d.year
        """,
    )

    got = {year: float(value) for year, value in result}
    expected = {2016: 6.95, 2017: 7.42, 2018: 12.79, 2019: 18.26, 2020: 9.29, 2021: 1.04}

    assert got == pytest.approx(expected, abs=0.01)