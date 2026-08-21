-- 訂單明細事實表:粒度 = 一筆訂單品項(order_id + order_item_id)。
-- 供「商品/類別/賣家」層級的營收分析。
with items as (
    select * from {{ ref('stg_order_items') }}
),
orders as (
    select order_id, customer_id, order_status, purchased_at from {{ ref('stg_orders') }}
),
customers as (
    select customer_id, customer_unique_id from {{ ref('stg_customers') }}
)

select
    -- 代理鍵:order_id + order_item_id 組合成唯一鍵
    {{ dbt_utils.generate_surrogate_key(['i.order_id', 'i.order_item_id']) }} as order_item_key,

    i.order_id,
    i.order_item_id,
    i.product_id,                               -- FK → dim_products
    i.seller_id,                                -- FK → dim_sellers
    c.customer_unique_id,                       -- FK → dim_customers
    date(o.purchased_at)    as order_date,       -- FK → dim_date
    o.order_status,

    -- 度量
    i.price,
    i.freight_value,
    i.price + i.freight_value as item_revenue
from items i
left join orders o    on i.order_id = o.order_id
left join customers c on o.customer_id = c.customer_id
