import argparse
import time
from executor import run_sql_file
from load import load_all


INIT_FILES = [
    "SQL/Bronze/bronze_ddl.sql",
    "SQL/Silver/silver_ddl.sql",
    "SQL/Gold/gold_ddl.sql",
]

SILVER_FILES = [
    "SQL/Silver/customers/insertion.sql",
    "SQL/Silver/exchange_rates/insertion.sql",
    "SQL/Silver/products/insertion.sql",
    "SQL/Silver/sales/insertion.sql",
    "SQL/Silver/stores/insertion.sql",
]

GOLD_FILES = [
    "SQL/Gold/dim_customers/insertion.sql",
    "SQL/Gold/dim_products/insertion.sql",
    "SQL/Gold/dim_stores/insertion.sql",
    "SQL/Gold/dim_date/insertion.sql",
    "SQL/Gold/fact_sales/insertion.sql",
]


def run_files(paths):
    for path in paths:
        run_sql_file(path)


def stage_init():
    run_files(INIT_FILES)


def stage_bronze():
    load_all()


def stage_silver():
    run_files(SILVER_FILES)


def stage_gold():
    run_files(GOLD_FILES)


STAGES = {
    "init": stage_init,
    "bronze": stage_bronze,
    "silver": stage_silver,
    "gold": stage_gold,
}


def main():
    parser = argparse.ArgumentParser(description="Run the data warehouse pipeline")
    parser.add_argument(
        "--stage",
        choices=["all", *STAGES],
        default="all",
        help="stage to run (default: all). 'init' drops and recreates every table.",
    )
    args = parser.parse_args()

    names = list(STAGES) if args.stage == "all" else [args.stage]

    for name in names:
        print(f"=== stage: {name}")
        start = time.time()
        STAGES[name]()
        print(f"=== {name} finished in {time.time() - start:.1f}s")

    print("Pipeline finished")


if __name__ == "__main__" :
    
    main()