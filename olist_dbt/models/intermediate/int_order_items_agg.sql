-- 把「訂單明細」彙總到訂單層級(一筆 = 一張訂單),供 fct_orders 使用。
select
    order_id,
    count(*)                    as num_items,       -- 品項數
    count(distinct product_id)  as num_products,     -- 相異商品數
    count(distinct seller_id)   as num_sellers,      -- 涉及賣家數
    sum(price)                  as total_price,       -- 商品總額(不含運)
    sum(freight_value)          as total_freight      -- 總運費
from {{ ref('stg_order_items') }}
group by order_id
