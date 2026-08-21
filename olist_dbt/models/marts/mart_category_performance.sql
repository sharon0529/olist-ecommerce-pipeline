-- 商品類別績效:以明細事實表 join 商品維度,算各類別的銷量與營收。
select
    p.category,
    count(distinct i.order_id)          as orders,
    count(*)                            as items_sold,
    round(sum(i.item_revenue), 2)       as revenue,       -- 含運
    round(sum(i.price), 2)              as product_sales, -- 不含運
    round(avg(i.price), 2)              as avg_item_price
from {{ ref('fct_order_items') }} i
join {{ ref('dim_products') }} p using (product_id)
group by p.category
order by revenue desc
