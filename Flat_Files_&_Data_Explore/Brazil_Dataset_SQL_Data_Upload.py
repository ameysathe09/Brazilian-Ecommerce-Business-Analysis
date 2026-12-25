
from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

# ------------------------- CONFIG -------------------------

DB_HOST = "localhost"
DB_PORT = 3306
DB_USER = "root"
DB_PASSWORD ="Jake_99Peralta"               #"your_mysql_password"
DB_NAME = "olist"

DATA_DIR = Path(r'/Volumes/SSD/Amey/Amey Work/Project/Brazil_Ecommerce_Dataset')

# ----------------------------------------------------------

FILES = {
    "olist_customers_dataset.csv": "customers",
    "olist_geolocation_dataset.csv": "geolocation",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_orders_dataset.csv": "orders",
    "olist_products_dataset.csv": "products",
    "olist_sellers_dataset.csv": "sellers",
    "product_category_name_translation.csv":
        "category_name_translation",
}

DATE_COLS = {
    "orders": [
        "order_purchase_timestamp",
        "order_approved_at",
        "order_delivered_carrier_date",
        "order_delivered_customer_date",
        "order_estimated_delivery_date",
    ],
    "order_items": [
        "shipping_limit_date",
    ],
    "order_reviews": [
        "review_creation_date",
        "review_answer_timestamp",
    ],
}


def main():

    # 1. Create a connection to the MySQL server
    server_url = URL.create(
        "mysql+pymysql",
        username=DB_USER,
        password=DB_PASSWORD,
        host=DB_HOST,
        port=DB_PORT,
    )

    server_engine = create_engine(server_url)

    # 2. Create the database if it does not exist
    with server_engine.begin() as conn:
        conn.exec_driver_sql(
            f"CREATE DATABASE IF NOT EXISTS `{DB_NAME}` "
            "CHARACTER SET utf8mb4 "
            "COLLATE utf8mb4_unicode_ci"
        )

    # 3. Connect to the project database
    engine = create_engine(
        server_url.set(
            database=DB_NAME,
            query={"charset": "utf8mb4"}
        ),
        pool_pre_ping=True,
    )

    try:
        # 4. Import each CSV file
        for csv_name, table in FILES.items():

            path = DATA_DIR / csv_name

            if not path.exists():
                print(f"[MISSING] {path}")
                continue

            print(f"[LOADING] {csv_name}")

            df = pd.read_csv(path, low_memory=False)

            # Convert specified columns to datetime
            for col in DATE_COLS.get(table, []):

                if col not in df.columns:
                    raise ValueError(
                        f"Missing date column: {col} in {csv_name}"
                    )

                df[col] = pd.to_datetime(
                    df[col],
                    errors="coerce"
                )

            # Upload DataFrame to MySQL
            df.to_sql(
                name=table,
                con=engine,
                if_exists="replace",
                index=False,
                chunksize=2000,
                method="multi",
            )

            print(
                f"[SUCCESS] {table}: "
                f"{len(df):,} rows imported"
            )

        print("\nImport process finished.")
        print("Next: validate the tables in DBeaver.")

    finally:
        engine.dispose()
        server_engine.dispose()


if __name__ == "__main__":
    main()
