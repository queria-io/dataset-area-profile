{# 人口と世帯数の推移。1 行が地域・出典・時点の 1 組 (縦長)。
   出典 (source) ごとに別の系列として持ち、国勢調査と住民基本台帳を 1 本の系列に混ぜない。
   国勢調査は 5 年ごとに住んでいる人を数え (10 月 1 日)、住民基本台帳は住民票の登録を数える (毎年の調査期日) ので、
   同じ地域・同じ年でも値が違う。値の無い地域・時点は行を作らず、別の出典の値で埋めない。
   町丁目の住民基本台帳は、町丁目別の値を公開している自治体だけ #}

-- 市区町村の国勢調査。令和7年の表に、令和7年の区域に組み替えた令和2年の値も載っている
with census_city_2025 as (
    select area_code, date '2025-10-01' as reference_date, population, households
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level in ('city', 'ward', 'town_village')
    union all
    select area_code, date '2020-10-01', population_2020, households_2020
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level in ('city', 'ward', 'town_village')
      -- 令和2年の値が無い町村 (07546) は行を作らない
      and population_2020 is not null
),

-- 政令指定都市の区が分かれる前の値は、今の区と区域が違う。市の今の区がすべてそろう年だけ使う
ward_split as (
    select w.parent_area, h.year
    from {{ ref('stg_e_stat_census_municipality_2025') }} w
    join {{ ref('stg_e_stat_census_municipality_history') }} h using (area_code)
    where w.area_level = 'ward'
    group by w.parent_area, h.year
    having count(h.population) < (
        select count(*)
        from {{ ref('stg_e_stat_census_municipality_2025') }} s
        where s.area_level = 'ward' and s.parent_area = w.parent_area
    )
),

-- 市区町村の国勢調査の 1980〜2015 年。合併した市区町村は合併後の区域で足した値
census_city_history as (
    select c.area_code, make_date(h.year, 10, 1) as reference_date, h.population, h.households
    from {{ ref('stg_e_stat_census_municipality_2025') }} c
    join {{ ref('stg_e_stat_census_municipality_history') }} h using (area_code)
    left join ward_split s on c.area_level = 'ward' and s.parent_area = c.parent_area and s.year = h.year
    where c.area_level in ('city', 'ward', 'town_village')
      and h.year < 2020
      and h.population is not null
      and s.year is null
),

-- 市区町村の住民基本台帳 (日本人住民と外国人住民の総計。2012 年以前は日本人住民だけ)。
-- 地域コードはその時点のもので、合併で無くなった市区町村の行も残す。
-- municipality には郡 (「東津軽郡」) と東京都の島しょ (「島しょ」) の集計行も入っているので除く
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
      and city_and_county not like '%郡'
      and city_and_county <> '島しょ'
      -- 値の無い行 (2024 年の浜松市の旧区など) は作らない
      and population_total is not null
),

-- 住民基本台帳に行の無い親の市 (特別区部 13100) は、調査期日ごとに区を足す。profile.indicators_by_city と同じ
ward as (
    select area_code as city_code, parent_area as parent_code
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level = 'ward'
),

registry_parent as (
    select w.parent_code as area_code, r.reference_date, sum(r.population) as population, sum(r.households) as households
    from registry_city r
    join ward w on w.city_code = r.area_code
    where w.parent_code not in (select area_code from registry_city)
    group by w.parent_code, r.reference_date
),

-- 町丁目の住民基本台帳。町丁目別の値を公開している自治体だけ
registry_small_area as (
    select key_code as area_code, reference_date, population, households
    from {{ ref('small_area_registry') }}
),

-- 町丁目の国勢調査 (令和2年)
census_small_area as (
    select key_code as area_code, date '2020-10-01' as reference_date, population, households
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
)

select 'city' as area_level, area_code, 'census' as source, reference_date,
    cast(population as bigint) as population, cast(households as bigint) as households
from census_city_2025
union all
select 'city', area_code, 'census', reference_date, cast(population as bigint), cast(households as bigint)
from census_city_history
union all
select 'city', area_code, 'registry', reference_date, cast(population as bigint), cast(households as bigint)
from registry_city
union all
select 'city', area_code, 'registry', reference_date, cast(population as bigint), cast(households as bigint)
from registry_parent
union all
select 'small_area', area_code, 'census', reference_date, cast(population as bigint), cast(households as bigint)
from census_small_area
union all
select 'small_area', area_code, 'registry', reference_date, cast(population as bigint), cast(households as bigint)
from registry_small_area
order by area_level, area_code, source, reference_date
