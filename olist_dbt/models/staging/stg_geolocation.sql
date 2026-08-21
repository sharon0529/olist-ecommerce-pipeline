-- 地理位置:郵遞區號前綴 → 經緯度。原始資料同一個 zip 有多筆(100 萬列),
-- 這裡只做型別清洗;「一個 zip 取一組代表座標」的去重留到 dim_geolocation。
with source as (
    select * from {{ source('raw_olist', 'geolocation') }}
)

select
    geolocation_zip_code_prefix,
    safe_cast(geolocation_lat as float64) as latitude,
    safe_cast(geolocation_lng as float64) as longitude,
    geolocation_city,
    geolocation_state
from source
