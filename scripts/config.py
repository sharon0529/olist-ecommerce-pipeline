"""
專案設定與資料表清單。
本專案主打 DA + BI,跑在 BigQuery Sandbox(免帳單)。
raw 層策略:9 張來源表全部整批全量覆寫(WRITE_TRUNCATE)。
"""
import os
from pathlib import Path
from dotenv import load_dotenv

# 讀取 .env(專案根目錄);找不到也不報錯,改用環境變數或預設值。
_REPO_ROOT = Path(__file__).resolve().parents[1]
load_dotenv(_REPO_ROOT / ".env")

# ---- GCP / BigQuery 設定 ----
GCP_PROJECT_ID = os.getenv("GCP_PROJECT_ID", "olist-ecommerce-portfolio")
BQ_LOCATION = os.getenv("BQ_LOCATION", "US")
RAW_DATASET = os.getenv("RAW_DATASET", "raw_olist")

# ---- 原始資料位置 ----
RAW_DATA_DIR = _REPO_ROOT / os.getenv("RAW_DATA_DIR", "data/raw")

# ---- 來源表 → CSV 檔名(BigQuery 表名 : 檔案)----
SOURCE_TABLES = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}
