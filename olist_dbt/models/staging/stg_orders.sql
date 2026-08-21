-- 訂單主表:清洗欄位型別。一筆 = 一張訂單。
with source as (
    select * from {{ source('raw_olist', 'orders') }}
)

select
    order_id,
    customer_id,
    order_status,
    -- 字串 → 時間戳(SAFE_CAST:格式不符或空值 → NULL,不會整批失敗)
    safe_cast(order_purchase_timestamp      as timestamp) as purchased_at,
    safe_cast(order_approved_at             as timestamp) as approved_at,
    safe_cast(order_delivered_carrier_date  as timestamp) as delivered_carrier_at,
    safe_cast(order_delivered_customer_date as timestamp) as delivered_customer_at,
    safe_cast(order_estimated_delivery_date as timestamp) as estimated_delivery_at
from source
