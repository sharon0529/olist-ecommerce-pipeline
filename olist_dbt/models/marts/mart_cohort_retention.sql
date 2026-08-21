-- 回購 cohort:以「首購月份」分群,看每群顧客在往後第 N 個月還有多少人回購。
-- Olist 回購率極低 → 矩陣會很稀疏,但這正是要呈現的洞察(顧客幾乎不回購),cohort 技法本身也是重點。
with orders as (
    select customer_unique_id, order_date
    from {{ ref('fct_orders') }}
    where order_status not in ('canceled', 'unavailable')
),
first_order as (
    select
        customer_unique_id,
        date_trunc(min(order_date), month) as cohort_month
    from orders
    group by customer_unique_id
),
activity as (
    select
        o.customer_unique_id,
        f.cohort_month,
        date_diff(date_trunc(o.order_date, month), f.cohort_month, month) as months_since
    from orders o
    join first_order f using (customer_unique_id)
),
cohort as (
    select
        cohort_month,
        months_since,
        count(distinct customer_unique_id) as active_customers
    from activity
    group by cohort_month, months_since
)
select
    cohort_month,
    months_since,
    active_customers,
    -- 該 cohort 的初始人數(months_since = 0)
    max(if(months_since = 0, active_customers, null)) over (partition by cohort_month) as cohort_size,
    round(
        active_customers
        / max(if(months_since = 0, active_customers, null)) over (partition by cohort_month)
        * 100, 2
    ) as retention_pct
from cohort
order by cohort_month, months_since
