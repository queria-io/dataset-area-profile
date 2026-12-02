{{ config(alias='industry') }}

{# 業種 (日本標準産業分類の中分類) ごとの全国の店舗・施設の数と、全国の需要 (国勢調査の人口・世帯) の合計。
   1 行が中分類 1 つ。地域の 1 店あたりの人口を全国と比べるときの基準にする。
   店舗・施設は profile.mesh_250m_facility と、需要は profile.mesh_250m と同じ数え方なので、
   メッシュの値を足して割ったものと全国の値を同じ物差しで比べられる #}

with facility as (
    select industry_code, count(*) as facility_count
    from {{ ref('profile_mesh_250m_facility') }}
    where industry_code is not null
    group by industry_code
),

national as (
    select
        sum(census_population) as population,
        sum(census_population_under_15) as population_under_15,
        sum(census_population_15_64) as population_15_64,
        sum(census_population_65_over) as population_65_over,
        sum(census_households) as households
    from {{ ref('profile_mesh_250m') }}
),

name as (
    select industry_code, industry_name
    from read_csv('reference/industry.csv', header = true, all_varchar = true)
)

select
    f.industry_code,
    n.industry_name,
    f.facility_count,
    cast(a.population as bigint) as population,
    cast(a.population_under_15 as bigint) as population_under_15,
    cast(a.population_15_64 as bigint) as population_15_64,
    cast(a.population_65_over as bigint) as population_65_over,
    cast(a.households as bigint) as households
from facility f
left join name n using (industry_code)
cross join national a
order by f.industry_code
