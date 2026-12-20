import pandas as pd
from database import PROJECT_ROOT , get_engine
from sqlalchemy import text


DATA_DIR = PROJECT_ROOT / "Datasets"

SOURCES = {
    "customers" : (
        "Customers.csv",
        {
            "CustomerKey": "customer_key",
            "Gender": "gender",
            "Name": "customer_name",
            "City": "city",
            "State Code": "state_code",
            "State": "state",
            "Zip Code": "zip_code",
            "Country": "country",
            "Continent": "continent",
            "Birthday": "birthday",
        },
    ),
    "exchange_rates" : (
        "Exchange_Rates.csv",
        {
            "Date": "exchange_date",
            "Currency": "currency",
            "Exchange": "exchange",
        },
    ),
    "products" : (
        "Products.csv",
        {
            "ProductKey": "product_key",
            "Product Name": "product_name",
            "Brand": "brand",
            "Color": "color",
            "Unit Cost USD": "unit_cost_usd",
            "Unit Price USD": "unit_price_usd",
            "SubcategoryKey": "subcategory_key",
            "Subcategory": "subcategory",
            "CategoryKey": "category_key",
            "Category": "category",
        },
    ),
    "sales" : (
        "Sales.csv",
        {
            "Order Number": "order_number",
            "Line Item": "line_item",
            "Order Date": "order_date",
            "Delivery Date": "delivery_date",
            "CustomerKey": "customer_key",
            "StoreKey": "store_key",
            "ProductKey": "product_key",
            "Quantity": "quantity",
            "Currency Code": "currency_code",
        },
    ),
    "stores" : (
        "Stores.csv",
        {
            "StoreKey": "store_key",
            "Country": "country",
            "State": "state",
            "Square Meters": "square_meters",
            "Open Date": "open_date",
        },
    ),
}


def read_csv_safe(path) :

    options = dict( dtype = str , keep_default_na = False )

    try :
        return pd.read_csv(path, encoding="utf-8-sig", **options)
    
    except UnicodeDecodeError :
        return pd.read_csv(path , encoding = "latin-1" , **options)


def load_csv_to_bronze(table_name, engine):

    file_name, columns = SOURCES[table_name]

    df = read_csv_safe(DATA_DIR / file_name)

    df.columns = [c.strip() for c in df.columns]

    if list(df.columns) != list(columns):
        raise ValueError(
            f"{file_name}: unexpected columns.\n"
            f"  expected: {list(columns)}\n"
            f"  found:    {list(df.columns)}"
        )

    df = df.rename(columns = columns)

    with engine.begin() as conn:

        conn.execute(text(f"TRUNCATE TABLE bronze.{table_name}"))

        df.to_sql(

            table_name ,
            conn ,
            schema="bronze" ,
            if_exists="append" ,
            index = False ,
            chunksize=5000 ,
            method="multi" ,

        )

        loaded = conn.execute(text(f"SELECT count(*) FROM bronze.{table_name}")).scalar_one()

    if loaded != len(df):
        raise RuntimeError(f"bronze.{table_name}: expected {len(df)} rows, found {loaded}")

    print(f"Loaded {loaded:,} rows into bronze.{table_name}")

    return loaded


def load_all(engine=None):

    engine = engine or get_engine()

    for table_name in SOURCES:
        load_csv_to_bronze(table_name, engine)


if __name__ == "__main__" :

    load_all()