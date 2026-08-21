-- 地理維度:粒度 = 郵遞區號前綴。
-- 原始 100 萬列、同一 zip 多筆座標 → 去重成「一 zip 一組代表座標」(取平均經緯度),
-- 否則事實表 join 會嚴重放大列數。
select
    geolocation_zip_code_prefix                  as zip_code_prefix,
    avg(latitude)                                as latitude,
    avg(longitude)                               as longitude,
    any_value(geolocation_city)                  as city,
    any_value(geolocation_state)                 as state
from {{ ref('stg_geolocation') }}
group by geolocation_zip_code_prefix
