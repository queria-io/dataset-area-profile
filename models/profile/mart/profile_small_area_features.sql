{# 町丁目ごとの、似た町丁目を探すための指標のベクトル。1 行が町丁目 1 つ。
   profile.indicators_by_small_area の 12 個の指標を ln(1 + x) にし、対象の町丁目の平均を 0、標準偏差を 1 にそろえて並べる。
   対象は、国勢調査の人口が 50 人以上で、年齢別の人口が秘匿されておらず、10 km 以内に駅がある町丁目。
   最寄り駅の乗降客数が公表されていない町丁目は、乗降客数を 0 として入れる (除くと北海道・東北の町丁目が約 1.9 万件抜ける) #}

{% set features = [
    'census_population_density',
    'under_15_share',
    'aged_65_over_share',
    'aged_75_over_share',
    'household_size',
    'food_per_1000',
    'grocery_per_1000',
    'shopping_per_1000',
    'medical_per_1000',
    'education_per_1000',
    'nearest_station_distance_m',
    'nearest_station_passenger_count',
] %}

with indicators as (
    select
        key_code,
        census_population_density,
        census_population_under_15 + census_population_15_64 + census_population_65_over as population_with_age,
        100.0 * census_population_under_15 / population_with_age as under_15_share,
        100.0 * census_population_65_over / population_with_age as aged_65_over_share,
        100.0 * census_population_75_over / population_with_age as aged_75_over_share,
        census_population / census_households as household_size,
        1000.0 * food_count / census_population as food_per_1000,
        1000.0 * grocery_count / census_population as grocery_per_1000,
        1000.0 * shopping_count / census_population as shopping_per_1000,
        1000.0 * medical_count / census_population as medical_per_1000,
        1000.0 * education_count / census_population as education_per_1000,
        nearest_station_distance_m,
        coalesce(nearest_station_passenger_count, 0) as nearest_station_passenger_count
    from {{ ref('profile_indicators_by_small_area') }}
    where census_population >= 50
      and census_households > 0
      and census_population_density is not null
      and census_population_under_15 + census_population_15_64 + census_population_65_over > 0
      and nearest_station_distance_m is not null
),

logged as (
    select
        key_code,
        {% for feature in features -%}
        ln(1 + {{ feature }}) as {{ feature }}{{ "," if not loop.last }}
        {% endfor %}
    from indicators
)

select
    key_code,
    [
        {% for feature in features -%}
        ({{ feature }} - avg({{ feature }}) over ()) / stddev_pop({{ feature }}) over (){{ "," if not loop.last }}
        {% endfor %}
    ]::float[] as features
from logged
order by key_code
