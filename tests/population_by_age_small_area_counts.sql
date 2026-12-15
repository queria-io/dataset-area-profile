-- 男女別の階級計に年齢不詳を足し、小地域ごとに元表の総数と照合する
with expected as (
    select area_code, value as total
    from {{ ref('stg_e_stat_census_small_area_age') }}
    where item_code = '0010'
),
actual as (
    select key_code, secrecy, age_unknown, [
        {% for sex in ['male', 'female'] %}
        {% for start in range(0, 75, 5) %}
        {{ sex }}_{{ start }}_{{ start + 4 }},
        {% endfor %}
        {{ sex }}_75_over{{ ',' if not loop.last }}
        {% endfor %}
    ] as counts
    from {{ ref('profile_population_by_age_and_small_area') }}
)
select key_code
from actual
left join expected on key_code = area_code
where case
    when secrecy = '秘匿' then list_count(counts) <> 0 or age_unknown is not null
    else list_count(counts) <> 32 or age_unknown is null or age_unknown < 0
        or list_sum(counts) + age_unknown is distinct from total
end
