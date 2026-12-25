{# 250m メッシュの範囲 (中心から緯度 3.75 秒 (1/960 度)・経度 5.625 秒 (1/640 度) の四角形)。
   mesh_250m_hazard が都道府県ごとの重なりの計算 (macros/hazard_zoning.sql) で読む。
   公開しない途中の表なので、ビルドの間だけ使うファイル (profiles.yml の scratch) に置く #}

{{ config(materialized='build_table', database='scratch', schema='main') }}

with mesh as (
    select
        mesh_code as unit_id,
        prefecture_code,
        city_code,
        longitude,
        latitude,
        st_makeenvelope(longitude - 1 / 640.0, latitude - 1 / 960.0, longitude + 1 / 640.0, latitude + 1 / 960.0) as geometry
    from {{ ref('mesh_250m_base') }}
),

-- 都道府県の決まらないメッシュ (海の上など) は、近い都道府県と一緒に計算する。
-- 近さは、1 次メッシュと都道府県の組ごとのメッシュの平均の位置で比べる
place as (
    select prefecture_code, avg(longitude) as longitude, avg(latitude) as latitude
    from mesh
    where prefecture_code is not null
    group by prefecture_code, substr(unit_id, 1, 4)
),

nearest as (
    select
        m.unit_id,
        arg_min(p.prefecture_code, (p.longitude - m.longitude) ** 2 + (p.latitude - m.latitude) ** 2) as batch_code
    from mesh m
    cross join place p
    where m.prefecture_code is null
    group by m.unit_id
)

select
    m.unit_id,
    m.prefecture_code,
    m.city_code,
    coalesce(m.prefecture_code, n.batch_code) as batch_code,
    m.longitude,
    m.latitude,
    m.geometry,
    st_area(m.geometry) as unit_area
from mesh m
left join nearest n using (unit_id)
where m.geometry is not null
