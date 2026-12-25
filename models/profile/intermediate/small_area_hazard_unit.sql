{# 町丁目の範囲。small_area_hazard が都道府県ごとの重なりの計算 (macros/hazard_zoning.sql) で読む。
   フックからは ephemeral の stg を読めないので、公開しない途中の表なので、ビルドの間だけ使うファイル (profiles.yml の scratch) に置く #}

{{ config(materialized='build_table', database='scratch', schema='main') }}

select
    key_code as unit_id,
    prefecture_code,
    prefecture_code || city_code as city_code,
    prefecture_code as batch_code,
    centroid_longitude as longitude,
    centroid_latitude as latitude,
    geometry,
    st_area(geometry) as unit_area
from {{ ref('stg_e_stat_small_area') }}
where length(key_code) in (9, 11)
  and geometry is not null
