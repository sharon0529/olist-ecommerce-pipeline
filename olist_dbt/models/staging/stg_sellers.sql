-- 賣家:欄位單純,直接沿用。
with source as (
    select * from {{ source('raw_olist', 'sellers') }}
)

select
    seller_id,
    seller_zip_code_prefix,
    seller_city,
    seller_state
from source
