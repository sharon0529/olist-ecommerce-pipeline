-- 評價去重到訂單層級:少數訂單有多則評價,取「最新一則」的分數。
select
    order_id,
    review_score,
    review_created_at
from (
    select
        *,
        row_number() over (partition by order_id order by review_created_at desc) as rn
    from {{ ref('stg_order_reviews') }}
)
where rn = 1
