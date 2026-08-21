-- 評價:一筆 = 一則評分。評論標題/內文多為空(選填),分析主要用 review_score。
with source as (
    select * from {{ source('raw_olist', 'order_reviews') }}
)

select
    review_id,
    order_id,
    safe_cast(review_score as int64) as review_score,        -- 1~5 星
    review_comment_title,
    review_comment_message,
    safe_cast(review_creation_date   as timestamp) as review_created_at,
    safe_cast(review_answer_timestamp as timestamp) as review_answered_at
from source
