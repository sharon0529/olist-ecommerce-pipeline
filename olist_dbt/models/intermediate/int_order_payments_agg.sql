-- 把「付款」彙總到訂單層級。一張訂單可能多次/多種付款,取總額與主要付款方式。
select
    order_id,
    sum(payment_value)          as total_payment,      -- 實付總額
    count(*)                    as num_payments,        -- 付款次數
    max(payment_installments)   as max_installments,    -- 最大分期數
    -- 主要付款方式 = 金額最大的那筆的類型
    array_agg(payment_type order by payment_value desc limit 1)[offset(0)] as primary_payment_type
from {{ ref('stg_order_payments') }}
group by order_id
