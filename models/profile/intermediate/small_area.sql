{{ config(materialized='ephemeral') }}

{# 町丁目 (国勢調査の小地域、令和2年の境界)。1 行が 9 桁か 11 桁の小地域 1 つ。
   city_code と city_and_county は今の市区町村 (政令指定都市は区)。令和2年のあとに再編された市区町村では、
   key_code の頭 5 桁 (調査の年の市区町村) と違う #}

select
    s.* exclude (city_code, city_and_county),
    coalesce(r.city_code, s.prefecture_code || s.city_code) as city_code,
    coalesce(r.city_and_county, s.city_and_county) as city_and_county
from {{ ref('stg_e_stat_small_area') }} s
left join {{ ref('reorganized_small_area') }} r using (key_code)
where length(s.key_code) in (9, 11)
