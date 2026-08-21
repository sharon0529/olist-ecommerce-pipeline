-- 顧客:一筆 = 一個「下單身分」(customer_id,每張訂單一個)。
-- customer_unique_id 才是「同一個真人」→ RFM / 回購分析要用它。
with source as (
    select * from {{ source('raw_olist', 'customers') }}
)

select
    customer_id,           -- 每張訂單的顧客識別(一次性)
    customer_unique_id,    -- 真人識別(跨訂單)
    customer_zip_code_prefix,   -- 郵遞區號前綴(保留字串,含前導零)
    customer_city,
    customer_state
from source
