-- 訂單明細:一筆 = 訂單裡的一個品項(一張訂單可有多筆)。
with source as (
    select * from {{ source('raw_olist', 'order_items') }}
)

select
    order_id,
    safe_cast(order_item_id as int64)  as order_item_id,   -- 該訂單內的品項序號 1,2,3...
    product_id,
    seller_id,
    safe_cast(shipping_limit_date as timestamp) as shipping_limit_at,
    safe_cast(price         as numeric) as price,           -- 商品售價
    safe_cast(freight_value as numeric) as freight_value    -- 運費
from source
