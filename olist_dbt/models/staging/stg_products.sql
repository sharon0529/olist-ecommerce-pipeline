-- 商品:清洗型別,並修正來源欄名的拼字錯誤 lenght → length。
with source as (
    select * from {{ source('raw_olist', 'products') }}
)

select
    product_id,
    product_category_name,                                          -- 葡萄牙文類別(英文名在 dim 用翻譯表補)
    safe_cast(product_name_lenght        as int64)   as product_name_length,
    safe_cast(product_description_lenght as int64)   as product_description_length,
    safe_cast(product_photos_qty         as int64)   as product_photos_qty,
    safe_cast(product_weight_g           as numeric) as product_weight_g,
    safe_cast(product_length_cm          as numeric) as product_length_cm,
    safe_cast(product_height_cm          as numeric) as product_height_cm,
    safe_cast(product_width_cm           as numeric) as product_width_cm
from source
