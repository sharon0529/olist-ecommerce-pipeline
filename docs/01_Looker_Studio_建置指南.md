# Looker Studio 建置指南 — 連接 BigQuery marts

> 目標:把 `looker_studio_dashboard_mockup.html` 的版面,在 Looker Studio 用真實 BigQuery 資料做出來。
> 前置:里程碑 1–5 已完成,BigQuery `olist-ecommerce-portfolio.marts` 下已有所有 mart 表。

---

## 0. 重要:Sandbox 能不能連 Looker Studio?
可以。Looker Studio **讀取** BigQuery 只是查詢(SELECT),Sandbox 完全支援。唯一注意:Sandbox 的表 60 天會過期,展示前若過期,重跑一次 `dbt build` 即可重建。

---

## 1. 建立報表與資料源

1. 開 [lookerstudio.google.com](https://lookerstudio.google.com) → **Create → Report**
2. 選 **BigQuery** 連接器 → 授權 → 專案選 `olist-ecommerce-portfolio` → 資料集 `marts`
3. 每張要用的 mart 表各加一個資料源(或先加 `fct_orders`,其餘用「Add data」陸續加)。建議先加這幾張:
   - `mart_revenue_monthly`、`mart_order_funnel`、`mart_delivery_review`
   - `mart_customer_rfm`、`mart_category_performance`、`mart_geo_sales`
   - `fct_orders`(給 KPI 記分卡用)

> 提示:每個圖表用「最貼近它的 mart」當資料源,不要全部塞 fct_orders 現算——這正是我們預先建 mart 的用意(查得快、邏輯集中)。

---

## 2. 圖表 × 資料源 對照(照這張擺就對)

| 版面區塊 | 圖表類型 | 資料源 | 維度 / 指標 |
|---|---|---|---|
| KPI:總營收 | 記分卡 Scorecard | `fct_orders` | SUM(total_price)(篩 status 非 canceled/unavailable) |
| KPI:訂單數 | 記分卡 | `fct_orders` | COUNT(order_id) |
| KPI:平均客單價 | 記分卡 | `fct_orders` | AVG(total_price) |
| KPI:平均評分 | 記分卡 | `fct_orders` | AVG(review_score) |
| KPI:準時到貨率 | 記分卡 | `fct_orders` | 自訂:非遲到/已送達 |
| 月營收趨勢 | 直條圖 Column | `mart_revenue_monthly` | 維度 order_month｜指標 gmv |
| 履約漏斗 | 長條圖(橫) Bar | `mart_order_funnel` | 維度 stage(依 stage_order 排序)｜指標 orders |
| **配送 × 評分** | 分組直條圖 | `mart_delivery_review` | 維度 delivery_bucket、分組 is_late｜指標 avg_review_score |
| 顧客 RFM 分群 | 圓餅/長條 | `mart_customer_rfm` | 維度 segment｜指標 記錄數 |
| 類別營收 Top | 長條圖(橫) | `mart_category_performance` | 維度 category｜指標 revenue(降序、Top 8) |
| 各州銷售 | 長條圖 或 地圖 | `mart_geo_sales` | 維度 state｜指標 gmv |

---

## 3. 逐步做第一個圖(以「月營收趨勢」示範)

1. 工具列 **Add a chart → Column chart**
2. 拉到畫布,右側 **Data source** 選 `mart_revenue_monthly`
3. **Dimension** 設 `order_month`;**Metric** 設 `gmv`
4. **Sort** 依 `order_month` 遞增
5. Style 分頁:單色(用莫蘭迪主色,如 #7E9B8F)、關掉多餘格線

其餘圖表比照「第 2 節對照表」設定即可。

## 4. 「準時到貨率」KPI 的自訂欄位
在 `fct_orders` 資料源新增計算欄位(Add field):
```
名稱:is_ontime
公式:CASE WHEN is_late = false AND delivered_customer_at IS NOT NULL THEN 1 ELSE 0 END
```
記分卡指標用 `AVG(is_ontime)` 並格式化為百分比;或用 `COUNT` 搭配篩選。

## 5. 版面與風格(對齊 mockup)
- 背景淺米白、卡片白底、單一主色(莫蘭迪灰綠)、大量留白
- 「配送 × 評分」放大置中當主視覺,遲到組用暖色(赤陶)凸顯
- 頂部放期間 / 州別 / 類別 三個篩選器(Filter control),讓面試官能互動

## 6. 分享設定(給面試官看)
- 右上 **Share** → 「知道連結的任何人可**檢視**」(不要給編輯)
- 複製連結,放進履歷與作品集網站的 BI 視角

---

## 7. 完成後回填
- [ ] 截圖 dashboard 存成 `docs/looker_dashboard.png`(作品集文件與網站要用)
- [ ] 把公開檢視連結記到 README
