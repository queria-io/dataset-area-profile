{# 郵便番号ごとの指標。1 行が郵便番号 1 つ (japan_address_code.address.postal_code_areas)。
   公式の郵便番号の区域は無いので、町丁目の値 (profile_indicators_by_small_area) を、郵便番号と小地域の対応の割合
   (postal_code_small_area.small_area_share) で按分して合計する。どの値も推計値 #}

with share as (
    select postal_code, key_code, small_area_share
    from {{ ref('stg_japan_address_code_postal_code_small_area') }}
),

area as (
    select postal_code, left(local_government_code, 5) as city_code, town_count
    from {{ ref('stg_japan_address_code_postal_code_area') }}
),

allocated as (
    select
        sh.postal_code,
        count(*) as small_area_count,
        sum(sa.census_population * sh.small_area_share) as census_population,
        sum(sa.census_households * sh.small_area_share) as census_households,
        sum(sa.census_population_under_15 * sh.small_area_share) as census_population_under_15,
        sum(sa.census_population_15_64 * sh.small_area_share) as census_population_15_64,
        sum(sa.census_population_65_over * sh.small_area_share) as census_population_65_over,
        sum(sa.census_population_75_over * sh.small_area_share) as census_population_75_over,
        sum(sa.facility_count * sh.small_area_share) as facility_count,
        sum(sa.food_count * sh.small_area_share) as food_count,
        sum(sa.grocery_count * sh.small_area_share) as grocery_count,
        sum(sa.shopping_count * sh.small_area_share) as shopping_count,
        sum(sa.medical_count * sh.small_area_share) as medical_count,
        sum(sa.education_count * sh.small_area_share) as education_count
    from share sh
    join {{ ref('profile_indicators_by_small_area') }} sa using (key_code)
    group by sh.postal_code
)

select
    a.postal_code,
    a.city_code,
    a.town_count,
    coalesce(v.small_area_count, 0) as small_area_count,
    cast(round(v.census_population) as bigint) as census_population,
    cast(round(v.census_households) as bigint) as census_households,
    cast(round(v.census_population_under_15) as bigint) as census_population_under_15,
    cast(round(v.census_population_15_64) as bigint) as census_population_15_64,
    cast(round(v.census_population_65_over) as bigint) as census_population_65_over,
    cast(round(v.census_population_75_over) as bigint) as census_population_75_over,
    round(100.0 * v.census_population_65_over
        / nullif(v.census_population_under_15 + v.census_population_15_64 + v.census_population_65_over, 0), 1) as census_aged_65_over_rate,
    cast(round(coalesce(v.facility_count, 0)) as bigint) as facility_count,
    cast(round(coalesce(v.food_count, 0)) as bigint) as food_count,
    cast(round(coalesce(v.grocery_count, 0)) as bigint) as grocery_count,
    cast(round(coalesce(v.shopping_count, 0)) as bigint) as shopping_count,
    cast(round(coalesce(v.medical_count, 0)) as bigint) as medical_count,
    cast(round(coalesce(v.education_count, 0)) as bigint) as education_count
from area a
left join allocated v using (postal_code)
order by a.postal_code
