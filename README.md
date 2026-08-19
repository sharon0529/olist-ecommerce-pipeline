# Olist E-Commerce 批次 ELT Pipeline

巴西電商公開資料(Olist)的批次資料工程專案:把靜態資料集重新工程化成一條「每日自動執行」的批次 ELT pipeline,並產出 BI 儀表板與顧客分析。

作品集以 **DE / BI / DA 三視角** 呈現同一套產出。

## 技術棧
Python · Apache Airflow (Docker) · Google BigQuery · dbt Core (三層星狀模型) · Looker Studio · GitHub

## 架構
原始 CSV → (Python 擷取器,按日增量) → BigQuery `raw_olist` → dbt `staging` → `intermediate` → `marts`(星狀模型)→ Looker Studio / 分析 SQL
全程由 Airflow `@daily` 排程、可 backfill;dbt test 作為資料品質關卡。

詳見 [`docs/00_架構設計.md`](../docs/00_架構設計.md)。

## 專案結構
```
olist-ecommerce-pipeline/
├── data/raw/            # 原始 Olist CSV(gitignore,需自行下載)
├── scripts/            # Python 擷取器 + BigQuery 載入
├── dags/               # Airflow DAG
├── olist_dbt/          # dbt 專案(staging / intermediate / marts)
│   ├── models/
│   ├── macros/
│   ├── seeds/
│   └── profiles.yml.example
├── requirements.txt    # 本地開發套件(版本鎖定)
└── .env.example
```

## 本地開發環境設定
```bash
# 1. 建虛擬環境(Python 3.13)
py -3.13 -m venv .venv
.venv/Scripts/activate        # Windows

# 2. 裝套件
pip install -r requirements.txt

# 3. 認證(使用 gcloud ADC,無需金鑰檔)
gcloud auth application-default login
gcloud auth application-default set-quota-project olist-ecommerce-portfolio

# 4. 設定檔
cp .env.example .env
cp olist_dbt/profiles.yml.example olist_dbt/profiles.yml

# 5. 驗證 dbt 連線
cd olist_dbt && dbt deps && dbt debug
```

## 資料來源
Kaggle: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
下載後解壓,將 9 個 CSV 放進 `data/raw/`。

## 進度
- [x] 里程碑 1:GCP 專案 + BigQuery + dbt 環境
- [ ] 里程碑 2:Python 擷取器 + 增量載入
- [ ] 里程碑 3:dbt staging → intermediate → marts 星狀模型
- [ ] 里程碑 4:dbt test + 顧客 SCD2
- [ ] 里程碑 5:Airflow DAG（Docker）
- [ ] 里程碑 6:分析 mart（漏斗 / RFM / cohort / 配送-評分）
- [ ] 里程碑 7:Looker Studio 儀表板
- [ ] 里程碑 8:交付文件 + SOP 圖
