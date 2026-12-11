{# 町丁目の範囲。small_area_hazard が都道府県ごとの重なりの計算 (macros/hazard_zoning.sql) で読む。
   フックからは ephemeral の stg を読めないので、ビルドの間だけあるメモリ上のデータベースに表として置く #}

{{ config(materialized='build_table', database='memory', schema='main') }}

select
    key_code as unit_id,
    prefecture_code,
    prefecture_code || city_code as city_code,
    centroid_longitude as longitude,
    centroid_latitude as latitude,
    geometry,
    st_area(geometry) as unit_area
from {{ ref('stg_e_stat_small_area') }}
where length(key_code) in (9, 11)
  and geometry is not null
  -- skip_hazard が true のときは区域も範囲も読まず、災害と都市計画の列を空にする (重い計算と区域の読み込みを飛ばす)
  {% if var('skip_hazard', false) %}and false{% endif %}
