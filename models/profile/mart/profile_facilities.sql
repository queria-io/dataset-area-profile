{# 店舗・施設の点を 250m メッシュ (4 分の 1 地域メッシュ) の順に並べた表。1 行が店舗・施設 1 件。
   profile.indicators_by_mesh_250m の facility_count などと同じ数え方 (place_industry) で、count_weight の合計がメッシュの件数になる。
   範囲の端のメッシュでは、メッシュの件数を面積で按分せず、この表の点のうち範囲に入るものの count_weight を合計する #}

with place as (
    select
        longitude,
        latitude,
        industry_code,
        industry_detail_code,
        count_weight,
        {{ mesh_250m_code('longitude', 'latitude') }} as mesh_code
    from {{ ref('place_industry') }}
    where latitude between 20 and 46 and longitude between 122 and 154
)

select
    mesh_code,
    substr(mesh_code, 1, 4) as mesh_80km_code,
    longitude,
    latitude,
    industry_code,
    industry_detail_code,
    {{ facility_category('industry_code') }} as category,
    count_weight
from place
order by mesh_code, longitude, latitude
