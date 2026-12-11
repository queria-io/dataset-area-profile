{# 250m メッシュの範囲 (中心から緯度 3.75 秒 (1/960 度)・経度 5.625 秒 (1/640 度) の四角形)。
   mesh_250m_hazard が都道府県ごとの重なりの計算 (macros/hazard_zoning.sql) で読む。
   ビルドの間だけあるメモリ上のデータベースに表として置く #}

{{ config(materialized='build_table', database='memory', schema='main') }}

select
    *,
    st_area(geometry) as unit_area
from (
    select
        mesh_code as unit_id,
        prefecture_code,
        city_code,
        longitude,
        latitude,
        st_makeenvelope(longitude - 1 / 640.0, latitude - 1 / 960.0, longitude + 1 / 640.0, latitude + 1 / 960.0) as geometry
    from {{ ref('mesh_250m_base') }}
)
where geometry is not null
-- skip_hazard が true のときは区域も範囲も読まず、災害と都市計画の列を空にする (重い計算と区域の読み込みを飛ばす)
{% if var('skip_hazard', false) %}  and false{% endif %}
