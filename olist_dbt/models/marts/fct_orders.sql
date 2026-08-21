-- 訂單事實表:粒度 = 一張訂單。
-- 把明細/付款/評價彙總上來,並算出配送時效指標。星狀模型的核心事實。
with orders as (
    select * from {{ ref('stg_orders') }}
),
customers as (
    select customer_id, customer_unique_id from {{ ref('stg_customers') }}
),
items as (
    select * from {{ ref('int_order_items_agg') }}
),
payments as (
    select * from {{ ref('int_order_payments_agg') }}
),
reviews as (
    select * from {{ ref('int_order_reviews_dedup') }}
)

select
    -- 鍵
    o.order_id,
    c.customer_unique_id,                       -- FK → dim_customers(真人)
    o.customer_id,                              -- 原始一次性顧客識別
    date(o.purchased_at)            as order_date,   -- FK → dim_date

    -- 狀態與時間
    o.order_status,
    o.purchased_at,
    o.approved_at,
    o.delivered_customer_at,
    o.estimated_delivery_at,

    -- 配送時效指標
    timestamp_diff(o.delivered_customer_at, o.purchased_at, day)        as delivery_days,       -- 實際配送天數
    timestamp_diff(o.estimated_delivery_at, o.delivered_customer_at, day) as days_early,         -- 比預估早幾天(負=遲到)
    o.delivered_customer_at > o.estimated_delivery_at                   as is_late,             -- 是否遲到

    -- 明細彙總
    coalesce(i.num_items, 0)        as num_items,
    coalesce(i.num_sellers, 0)      as num_sellers,
    coalesce(i.total_price, 0)      as total_price,        -- 商品額(GMV)
    coalesce(i.total_freight, 0)    as total_freight,      -- 運費

    -- 付款彙總
    p.total_payment,
    p.max_installments,
    p.primary_payment_type,

    -- 評價
    r.review_score
from orders o
left join customers c on o.customer_id = c.customer_id
left join items    i on o.order_id = i.order_id
left join payments p on o.order_id = p.order_id
left join reviews  r on o.order_id = r.order_id
