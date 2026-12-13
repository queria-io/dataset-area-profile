{# 店舗・施設の点を 250m メッシュ (4 分の 1 地域メッシュ) の順に並べた表。1 行が店舗・施設 1 件。
   profile.indicators_by_mesh_250m の facility_count などと同じ数え方 (place_industry) で、メッシュの件数の内訳になる。
   範囲の端のメッシュでは、メッシュの件数を面積で按分せず、この表の点が範囲に入るかで数える #}

with place as (
    select
        longitude,
        latitude,
        industry_code,
        industry_detail_code,
        registry_unlisted,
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
    registry_unlisted
from place
order by mesh_code, longitude, latitude
