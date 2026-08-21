-- 商品維度:粒度 = 商品。補上英文類別名(缺類別的補 'unknown')。
select
    p.product_id,
    p.product_category_name,                                    -- 原葡萄牙文類別
    coalesce(t.product_category_name_english,
             p.product_category_name, 'unknown') as category,   -- 英文類別(分析/儀表板用)
    p.product_weight_g,
    p.product_length_cm,
    p.product_height_cm,
    p.product_width_cm,
    p.product_photos_qty
from {{ ref('stg_products') }} p
left join {{ ref('stg_category_translation') }} t
    on p.product_category_name = t.product_category_name
