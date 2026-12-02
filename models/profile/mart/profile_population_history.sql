{{ config(alias='population_history') }}

{# 人口と世帯数の推移。1 行が地域・出典・時点の 1 組 (縦長)。
   出典 (source) ごとに別の系列として持ち、国勢調査と住民基本台帳を 1 本の系列に混ぜない。
   国勢調査は 5 年ごとに住んでいる人を数え (10 月 1 日)、住民基本台帳は住民票の登録を数える (毎年の調査期日) ので、
   同じ地域・同じ年でも値が違う。値の無い地域・時点は行を作らず、別の出典の値で埋めない。
   町丁目の住民基本台帳は、町丁目別の値を公開している自治体だけ #}

-- 市区町村の国勢調査。令和7年の表に令和2年の値も載っている
with census_city as (
    select area as area_code, date '2025-10-01' as reference_date, population, households
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level in ('city', 'ward', 'town_village')
    union all
    select area, date '2020-10-01', population_2020, households_2020
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level in ('city', 'ward', 'town_village')
),

-- 市区町村の住民基本台帳 (日本人住民と外国人住民の総計。2012 年以前は日本人住民だけ)。
-- 地域コードはその時点のもので、合併で無くなった市区町村の行も残す
registry_city as (
    select
        area_code,
        reference_date,
        population_total as population,
        households
    from {{ ref('stg_e_stat_resident_registry_population') }}
    where area_level = 'municipality'
      and area_code is not null
      and resident_kind = if(year >= 2013, 'total', 'japanese')
),

-- 町丁目の住民基本台帳。町丁目別の値を公開している自治体だけ
registry_small_area as (
    select key_code as area_code, reference_date, population, households
    from {{ ref('stg_small_area_registry') }}
),

-- 町丁目の国勢調査 (令和2年)
census_small_area as (
    select key_code as area_code, date '2020-10-01' as reference_date, jinko as population, setai as households
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
)

select 'city' as area_level, area_code, 'census' as source, reference_date,
    cast(population as bigint) as population, cast(households as bigint) as households
from census_city
union all
select 'city', area_code, 'registry', reference_date, cast(population as bigint), cast(households as bigint)
from registry_city
union all
select 'small_area', area_code, 'census', reference_date, cast(population as bigint), cast(households as bigint)
from census_small_area
union all
select 'small_area', area_code, 'registry', reference_date, cast(population as bigint), cast(households as bigint)
from registry_small_area
order by area_level, area_code, source, reference_date
