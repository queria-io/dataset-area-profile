{{ config(materialized='ephemeral') }}

{# 区域の元のデータが収録している地域。1 行が layer (hazard_zone の layer) と地域コードの 1 組。
   area_code は都道府県 (2 桁) か市区町村 (5 桁、都市計画のデータは政令指定都市を市のコードで持つ)。
   ここに行の無い地域は「判定しない」で、列の値を NULL にする。
   洪水・大規模盛土・凹地・液状化は全国を収録とみなすので、ここには行を持たない #}

select distinct 'pluvial_flood' as layer, admin_code as area_code
from {{ ref('stg_nlftp_pluvial_flood_inundation') }}
union all
select distinct 'storm_surge', prefecture_code from {{ ref('stg_nlftp_storm_surge_inundation') }}
union all
select distinct 'tsunami', prefecture_code from {{ ref('stg_nlftp_tsunami_inundation') }}
union all
select distinct unnest(['landslide_warning', 'landslide_special_warning']), prefecture_code
from {{ ref('stg_nlftp_landslide_hazard_area') }}
union all
select distinct 'steep_slope_hazard_zone', prefecture_code from {{ ref('stg_nlftp_steep_slope_hazard_zone') }}
union all
select distinct 'landslide_prevention_zone', prefecture_code from {{ ref('stg_nlftp_landslide_prevention_zone') }}
union all
select distinct 'disaster_risk_area', prefecture_code from {{ ref('stg_nlftp_disaster_risk_area') }}
union all
select distinct 'use_district', city_code from {{ ref('stg_mlit_city_planning_use_districts') }}
union all
select distinct 'area_division', city_code from {{ ref('stg_mlit_city_planning_areas') }}
union all
-- 立地適正化計画は、計画の区域 (type_code 0) か誘導区域のある市区町村だけを収録とする
select distinct unnest(['residential_inducement', 'urban_function_inducement']), city_code
from {{ ref('stg_mlit_city_planning_location_optimization') }}
where layer = 'ritteki'
