-- 每月營收趨勢:訂單數、顧客數、GMV、運費、平均客單價。
select
    date_trunc(order_date, month)           as order_month,
    count(distinct order_id)                as orders,
    count(distinct customer_unique_id)      as customers,
    round(sum(total_price), 2)              as gmv,
    round(sum(total_freight), 2)            as freight,
    round(avg(total_price), 2)              as avg_order_value
from {{ ref('fct_orders') }}
where order_status not in ('canceled', 'unavailable')
group by order_month
order by order_month
