"""
載入引擎:把 Olist 原始 CSV 全量載入 BigQuery raw 層。

設計原則
--------
1. ELT:raw 層一律以「字串」原封不動載入(保留 zip code 前導零等),
   型別轉換交給 dbt staging。
2. 冪等:每張表用 WRITE_TRUNCATE 全量覆寫 → 重跑結果一致、不重複。
   (Sandbox 免費層禁止 DML,WRITE_TRUNCATE 這種 load job 不受限。)
"""
from __future__ import annotations

import logging

import pandas as pd
from google.cloud import bigquery

import config

logging.basicConfig(level=logging.INFO, format="%(asctime)s | %(levelname)s | %(message)s")
log = logging.getLogger("olist")


def get_client() -> bigquery.Client:
    return bigquery.Client(project=config.GCP_PROJECT_ID, location=config.BQ_LOCATION)


def ensure_dataset(client: bigquery.Client) -> None:
    ds = bigquery.Dataset(f"{config.GCP_PROJECT_ID}.{config.RAW_DATASET}")
    ds.location = config.BQ_LOCATION
    client.create_dataset(ds, exists_ok=True)


def _read_csv(filename: str) -> pd.DataFrame:
    """一律以字串讀取;缺值轉成 None(對應 BigQuery NULL)。"""
    df = pd.read_csv(config.RAW_DATA_DIR / filename, dtype=str)
    return df.where(pd.notna(df), None)


def load_table(client: bigquery.Client, table: str, filename: str) -> int:
    """整批全量覆寫一張表(raw 層全欄位設為 STRING)。回傳寫入列數。"""
    df = _read_csv(filename)
    table_id = f"{config.GCP_PROJECT_ID}.{config.RAW_DATASET}.{table}"
    job_config = bigquery.LoadJobConfig(
        schema=[bigquery.SchemaField(c, "STRING") for c in df.columns],
        write_disposition="WRITE_TRUNCATE",
    )
    client.load_table_from_dataframe(df, table_id, job_config=job_config).result()
    log.info(f"  {table}: 全量覆寫 {len(df):,} 筆")
    return len(df)
