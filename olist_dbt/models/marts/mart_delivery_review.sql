-- 配送時效 vs 評分:驗證「配送越慢/遲到 → 評分越低」。
-- 只看已送達且有評分的訂單。分「是否遲到」× 配送天數區間看平均評分與低分率。
with base as (
    select
        is_late,
        delivery_days,
        review_score,
        case
            when delivery_days <= 7  then '1) 0-7 天'
            when delivery_days <= 14 then '2) 8-14 天'
            when delivery_days <= 21 then '3) 15-21 天'
            else '4) 22+ 天'
        end as delivery_bucket
    from {{ ref('fct_orders') }}
    where delivered_customer_at is not null
      and review_score is not null
      and delivery_days is not null
)
select
    delivery_bucket,
    is_late,
    count(*)                                              as orders,
    round(avg(review_score), 2)                           as avg_review_score,
    round(countif(review_score <= 2) / count(*) * 100, 1) as low_review_pct   -- 1~2 星佔比
from base
group by delivery_bucket, is_late
order by delivery_bucket, is_late
