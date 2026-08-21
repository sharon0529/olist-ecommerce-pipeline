-- 顧客維度:粒度 = 真人(customer_unique_id)。
-- 來源的 customers 每張訂單一列,同一個真人可能多列 → 去重成一列。
select
    customer_unique_id,
    customer_zip_code_prefix,
    customer_city,
    customer_state
from (
    select
        *,
        row_number() over (partition by customer_unique_id order by customer_id) as rn
    from {{ ref('stg_customers') }}
)
where rn = 1
