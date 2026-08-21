-- 履約漏斗:訂單從「下單 → 核准 → 出貨(交給物流)→ 送達顧客」各階段還剩多少、轉換率多少。
-- 長格式(一階段一列),方便 Looker 畫漏斗圖。
with stages as (
    select
        count(*)                                        as total,
        countif(purchased_at is not null)              as purchased,
        countif(approved_at is not null)               as approved,
        countif(delivered_carrier_at is not null)      as shipped,
        countif(delivered_customer_at is not null)     as delivered
    from {{ ref('stg_orders') }}
),
funnel as (
    select 1 as stage_order, 'purchased' as stage, purchased as orders from stages
    union all select 2, 'approved',  approved  from stages
    union all select 3, 'shipped',   shipped   from stages
    union all select 4, 'delivered', delivered from stages
)
select
    stage_order,
    stage,
    orders,
    round(orders / max(orders) over () * 100, 1)                        as pct_of_total,   -- 相對第一階段
    round(orders / lag(orders) over (order by stage_order) * 100, 1)    as pct_of_prev     -- 相對前一階段(逐段轉換率)
from funnel
order by stage_order
