-- 付款:一筆 = 一次付款(一張訂單可有多次,如分次或多種付款方式)。
with source as (
    select * from {{ source('raw_olist', 'order_payments') }}
)

select
    order_id,
    safe_cast(payment_sequential   as int64)   as payment_sequential,   -- 該訂單第幾次付款
    payment_type,                                                        -- credit_card / boleto / voucher ...
    safe_cast(payment_installments as int64)   as payment_installments, -- 分期數
    safe_cast(payment_value        as numeric) as payment_value
from source
