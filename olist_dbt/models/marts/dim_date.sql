-- 日期維度:用 BigQuery 原生 generate_date_array 產生日期骨架(涵蓋資料期間)。
-- 讓儀表板能依 年/季/月/星期/是否週末 切分。
with dates as (
    select d as date_day
    from unnest(generate_date_array('2016-01-01', '2018-12-31')) as d
)

select
    date_day,
    extract(year    from date_day)          as year,
    extract(quarter from date_day)          as quarter,
    extract(month   from date_day)          as month,
    format_date('%B', date_day)             as month_name,
    extract(day     from date_day)          as day_of_month,
    extract(dayofweek from date_day)        as day_of_week,   -- 1=週日 ... 7=週六
    format_date('%A', date_day)             as day_name,
    extract(dayofweek from date_day) in (1, 7) as is_weekend
from dates
