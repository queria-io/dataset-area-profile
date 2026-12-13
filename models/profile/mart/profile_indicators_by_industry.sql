{# 業種 (日本標準産業分類の中分類と細分類) ごとの全国の店舗・施設の数と、全国の需要 (国勢調査の人口・世帯) の合計。
   1 行が中分類 (2 桁) か細分類 (4 桁) 1 つ。地域の 1 店あたりの人口を全国と比べるときの基準にする。
   店舗・施設は profile.facilities と、需要は profile.indicators_by_mesh_250m と同じ数え方なので、
   メッシュの値を足して割ったものと全国の値を同じ数え方で比較できる #}

with facility as (
    select
        industry_code,
        count(*) filter (where not registry_unlisted) as facility_count,
        count(*) filter (where registry_unlisted) as registry_unlisted_count
    from {{ ref('profile_facilities') }}
    where industry_code is not null
    group by industry_code
    union all
    select
        industry_detail_code,
        count(*) filter (where not registry_unlisted),
        count(*) filter (where registry_unlisted)
    from {{ ref('profile_facilities') }}
    where industry_detail_code is not null
    group by industry_detail_code
),

national as (
    select
        sum(census_population) as population,
        sum(census_population_under_15) as population_under_15,
        sum(census_population_15_64) as population_15_64,
        sum(census_population_65_over) as population_65_over,
        sum(census_households) as households
    from {{ ref('profile_indicators_by_mesh_250m') }}
),

-- 中分類の名称は reference/industry.csv、細分類の名称は poi の industry_detail_name
name as (
    select industry_code, industry_name
    from read_csv('reference/industry.csv', header = true, all_varchar = true)
    union all
    select industry_detail_code, any_value(industry_detail_name)
    from {{ ref('stg_poi_place') }}
    where industry_detail_code is not null
    group by industry_detail_code
)

select
    f.industry_code,
    if(length(f.industry_code) = 2, 'middle', 'detail') as industry_level,
    n.industry_name,
    f.facility_count,
    f.registry_unlisted_count,
    cast(a.population as bigint) as population,
    cast(a.population_under_15 as bigint) as population_under_15,
    cast(a.population_15_64 as bigint) as population_15_64,
    cast(a.population_65_over as bigint) as population_65_over,
    cast(a.households as bigint) as households
from facility f
left join name n using (industry_code)
cross join national a
order by f.industry_code
