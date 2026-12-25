{# 都道府県ごとの重なりの計算 (macros/hazard_zoning.sql の hazard_overlap_hooks) が何度も読むので表にする。
   公開しない途中の表なので、ビルドの間だけ使うファイル (profiles.yml の scratch) に置く #}
{# 行の並びは使わないので、元の表の順を保たずに 4 スレッドで読んで書く。順を保つと 1 スレッド分しか使わない。
   メモリの上限は、上限の外で数える GEOS の分を残して 10GB にする (macros/hazard_zoning.sql と同じ) #}
{{ config(
    materialized='build_table',
    database='scratch',
    schema='main',
    pre_hook=[
        {'sql': "SET preserve_insertion_order = false", 'transaction': false},
        {'sql': "SET memory_limit = '10GB'", 'transaction': false},
    ],
    post_hook=[
        {'sql': "RESET preserve_insertion_order", 'transaction': false},
        {'sql': "RESET memory_limit", 'transaction': false},
    ],
) }}

with zone as (
{# 町丁目と 250m メッシュに重ねる災害と都市計画の区域。元の表ごとに形をそろえ、1 つの表にする。
   layer が列の名前の元。浸水の区域は浸水深の区分の下限と上限 (m)、用途地域・区域区分・液状化は区分のコード、
   用途地域は指定容積率と建ぺい率も持つ。列の決め方は README の「作り方と注意」 #}

-- 洪水 (A31a、想定最大規模) の浸水深のランク。1=0.5m未満 2=0.5〜3m 3=3〜5m 4=5〜10m 5=10〜20m 6=20m以上
select
    'flood' as layer,
    null::integer as code,
    [0, 0.5, 3, 5, 10, 20][depth_rank]::double as depth_min_m,
    [0.5, 3, 5, 10, 20, 20][depth_rank]::double as depth_max_m,
    null::double as floor_area_ratio,
    null::double as building_coverage_ratio,
    geometry
from {{ ref('stg_nlftp_flood_inundation') }}

-- 内水・高潮・津波。下限の無い区分 (0.5m未満など) は 0、上限の無い区分 (20m以上など) は下限と同じ値にする
union all
select 'pluvial_flood', null, coalesce(depth_min_m, 0), coalesce(depth_max_m, depth_min_m), null, null, geometry
from {{ ref('stg_nlftp_pluvial_flood_inundation') }}
union all
select 'storm_surge', null, coalesce(depth_min_m, 0), coalesce(depth_max_m, depth_min_m), null, null, geometry
from {{ ref('stg_nlftp_storm_surge_inundation') }}
union all
select 'tsunami', null, coalesce(depth_min_m, 0), coalesce(depth_max_m, depth_min_m), null, null, geometry
from {{ ref('stg_nlftp_tsunami_inundation') }}

-- 土砂災害警戒区域は特別警戒区域を含む。指定前 (基礎調査の結果の公表段階) の区域も入れる
union all
select 'landslide_warning', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_landslide_hazard_area') }}
union all
select 'landslide_special_warning', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_landslide_hazard_area') }}
where zone_type = '土砂災害特別警戒区域'

union all
select 'steep_slope_hazard_zone', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_steep_slope_hazard_zone') }}
union all
select 'landslide_prevention_zone', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_landslide_prevention_zone') }}
union all
select 'disaster_risk_area', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_disaster_risk_area') }}
union all
select 'large_fill', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_large_fill_area') }}
union all
select 'low_lying', null, null, null, null, null, geometry
from {{ ref('stg_nlftp_low_lying_area') }}

-- 液状化の発生傾向。6 (評価対象外) は区域にしない
union all
select 'liquefaction', liquefaction_level, null, null, null, null, geom
from {{ ref('stg_reinfolib_liquefaction_tendency') }}
where liquefaction_level between 1 and 5

-- 用途地域。type_code が無い行 (「調整」) は用途地域にしない
union all
select 'use_district', type_code, null, null, floor_area_ratio, building_coverage_ratio, geometry
from {{ ref('stg_mlit_city_planning_use_districts') }}
where type_code between 1 and 13

-- 区域区分。21=都市計画区域 22=市街化区域 23=市街化調整区域 26=準都市計画区域
union all
select 'area_division', type_code, null, null, null, null, geometry
from {{ ref('stg_mlit_city_planning_areas') }}
where type_code in (21, 22, 23, 26)

-- 立地適正化計画の誘導区域。31=居住誘導区域 32=都市機能誘導区域
union all
select
    case type_code when 31 then 'residential_inducement' else 'urban_function_inducement' end,
    null, null, null, null, null, geometry
from {{ ref('stg_mlit_city_planning_location_optimization') }}
where layer = 'ritteki' and type_code in (31, 32)
),

-- 点の多い区域は升に分ける。分けないと、大きい区域 (洪水で最大 140 万点) にかかるメッシュ 1 つごとに区域の全部の点を
-- 読む。升の境界は 2 次メッシュ、3 次メッシュの境界と同じなので、250m メッシュが升をまたぐことはない
split_by_10km as (
    {{ split_zone('zone', 8, 12) }}
),

split_by_1km as (
    {{ split_zone('split_by_10km', 80, 120) }}
)

-- 外接する四角形 (xmin〜ymax) は、都道府県ごとの重なりの計算でその都道府県の範囲にかかる区域だけを読むのに使う
select *, st_xmin(geometry) as xmin, st_xmax(geometry) as xmax, st_ymin(geometry) as ymin, st_ymax(geometry) as ymax
from split_by_1km
