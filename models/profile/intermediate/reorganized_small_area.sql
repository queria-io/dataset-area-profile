{# 国勢調査 (令和2年) のあとに再編された市区町村の町丁目と、今の市区町村。2024 年に区を再編した浜松市が入る。
   町丁目の市区町村コードが今の行政区域に無いときに、町丁目の中の点が入る今の市区町村を当てる。
   区の対応表は持たないので、ほかの市区町村の再編も nlftp の行政区域が新しくなれば同じ規則で入る。
   公開しない途中の表なので、ビルドの間だけ使うファイル (profiles.yml の scratch) に置く #}

{{ config(materialized='build_table', database='scratch', schema='main') }}

with small_area as materialized (
    select key_code, prefecture_code, st_pointonsurface(geometry) as point
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
      and prefecture_code || city_code not in (select city_code from {{ ref('stg_nlftp_municipalities') }})
)

select s.key_code, m.city_code, m.city_and_county || coalesce(m.ward, '') as city_and_county
from small_area s
join {{ ref('stg_nlftp_municipalities') }} m
    on m.prefecture_code = s.prefecture_code
   and st_contains(m.geometry, s.point)
-- 境界の重なる所で 2 つに入る町丁目は、市区町村コードの小さいほうに入れる
qualify row_number() over (partition by s.key_code order by m.city_code) = 1
