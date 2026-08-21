-- 商品類別 葡萄牙文 → 英文 對照表(71 筆)。
with source as (
    select * from {{ source('raw_olist', 'category_translation') }}
)

select
    product_category_name,
    product_category_name_english
from source
