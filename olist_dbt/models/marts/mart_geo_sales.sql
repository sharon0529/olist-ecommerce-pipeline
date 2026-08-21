-- 各州銷售:以訂單事實表 join 顧客維度,算各州訂單數、顧客數、GMV。供地圖視覺化。
select
    c.customer_state                        as state,
    count(distinct f.order_id)              as orders,
    count(distinct f.customer_unique_id)    as customers,
    round(sum(f.total_price), 2)            as gmv,
    round(avg(f.total_price), 2)            as avg_order_value
from {{ ref('fct_orders') }} f
join {{ ref('dim_customers') }} c using (customer_unique_id)
where f.order_status not in ('canceled', 'unavailable')
group by state
order by gmv desc
