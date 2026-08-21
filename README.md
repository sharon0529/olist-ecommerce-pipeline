# Olist E-Commerce ELT + 分析

巴西電商公開資料(Olist)的 ELT 與分析專案:以 dbt 建三層星狀模型,產出 BI 儀表板與 DA 顧客分析。

**主打職缺:Data Analyst + BI Analyst。** 作品集以 **BI / DA 視角** 呈現同一套產出。
(DE 旗艦另立專案 B — 見 [`docs/00_架構設計.md`](../docs/00_架構設計.md) 的 scope 說明。)

## 技術棧
Python · Google BigQuery · dbt Core (三層星狀模型) · Looker Studio · GitHub

## 架構
原始 CSV(9 檔）→ (Python 全量載入) → BigQuery `raw_olist` → dbt `staging` → `intermediate` → `marts`(星狀模型)→ Looker Studio / 分析 SQL
全部用 view/table 全量重建(CREATE OR REPLACE);dbt test 作為資料品質關卡。跑在 BigQuery Sandbox(免帳單)。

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
- [x] 里程碑 2:raw 層 9 張表全量載入(~155 萬列)
- [ ] 里程碑 3:dbt staging → intermediate → marts 星狀模型
- [ ] 里程碑 4:dbt test 資料品質
- [ ] 里程碑 5:分析 mart（漏斗 / RFM / 回購 / 配送-評分）
- [ ] 里程碑 6:Looker Studio 儀表板
- [ ] 里程碑 7:交付文件 + SOP 圖
