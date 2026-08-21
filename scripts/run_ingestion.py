"""
擷取載入的命令列入口。

用法
----
# 載入全部 9 張來源表(冪等,可重跑)
python scripts/run_ingestion.py

# 只載入指定幾張表
python scripts/run_ingestion.py --tables orders customers
"""
import argparse

import config
import pipeline
from pipeline import log


def main():
    parser = argparse.ArgumentParser(description="Olist raw 層載入")
    parser.add_argument("--tables", nargs="+", metavar="TABLE",
                        help="只載入指定的表(預設全部)")
    args = parser.parse_args()

    tables = args.tables or list(config.SOURCE_TABLES)
    unknown = [t for t in tables if t not in config.SOURCE_TABLES]
    if unknown:
        parser.error(f"未知的表名:{unknown}。可用:{list(config.SOURCE_TABLES)}")

    client = pipeline.get_client()
    pipeline.ensure_dataset(client)

    log.info(f"載入 raw 層({len(tables)} 張表)")
    total = 0
    for table in tables:
        total += pipeline.load_table(client, table, config.SOURCE_TABLES[table])
    log.info(f"完成,共 {total:,} 筆")


if __name__ == "__main__":
    main()
