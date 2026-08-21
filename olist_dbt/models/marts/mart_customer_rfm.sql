-- RFM 分群:粒度 = 真人(customer_unique_id)。
-- 排除 canceled / unavailable 的訂單。以資料最後一天為「參考日」計算 Recency。
-- 註:Olist 回購率僅 3%,Frequency 高度集中在 1 → F 分數區辨力低,分群主要由 R、M 驅動(已在下方分群邏輯反映)。
with orders as (
    select
        customer_unique_id,
        order_date,
        total_price + total_freight as order_value
    from {{ ref('fct_orders') }}
    where order_status not in ('canceled', 'unavailable')
),
ref as (
    select max(order_date) as ref_date from orders
),
rfm as (
    select
        o.customer_unique_id,
        date_diff((select ref_date from ref), max(o.order_date), day) as recency_days,
        count(*)                                                      as frequency,
        round(sum(o.order_value), 2)                                  as monetary
    from orders o
    group by o.customer_unique_id
),
scored as (
    select
        *,
        -- R:越近期分數越高(recency_days 小 → 分數高)
        6 - ntile(5) over (order by recency_days)          as r_score,
        -- F、M:越大分數越高
        ntile(5) over (order by frequency)                 as f_score,
        ntile(5) over (order by monetary)                  as m_score
    from rfm
)
select
    *,
    -- 簡化版分群(考量 F 偏斜,主要用 R 與 M)
    case
        when r_score >= 4 and m_score >= 4 then 'Champions'          -- 近期又高消費
        when r_score >= 4                  then 'Recent'             -- 近期活躍
        when r_score <= 2 and m_score >= 4 then 'At Risk (high value)' -- 高價值但久未回來
        when r_score <= 2                  then 'Lost'               -- 久未購買
        else 'Regular'
    end as segment
from scored
