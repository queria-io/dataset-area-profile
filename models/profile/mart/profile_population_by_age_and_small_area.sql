{# 令和2年国勢調査。境界のある小地域だけを使い、内訳と重なる親の集計行を除く #}
with small_area as (
    select
        key_code,
        prefecture_code || city_code as city_code,
        centroid_longitude as longitude,
        centroid_latitude as latitude,
        {{ mesh_250m_code('centroid_longitude', 'centroid_latitude') }} as mesh_250m_code
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
),

age as (
    select
        area_code as key_code,
        secrecy,
        item_code,
        -- 秘匿の 0 は合算先に含まれるため、内訳を NULL にする
        case when secrecy <> '秘匿' then value::integer end as population
    from {{ ref('stg_e_stat_census_small_area_age') }}
    where item_code in ('0010', '0170', '0180', '0190')
       or item_code between '0220' and '0360' or item_code = '0400'
       or item_code between '0420' and '0560' or item_code = '0600'
)

select
    key_code,
    city_code,
    longitude,
    latitude,
    mesh_250m_code,
    left(mesh_250m_code, 4) as mesh_80km_code,
    {# 0〜4 歳から 70〜74 歳までは 10 刻み。75 歳以上は再掲の 3 区分を飛ばす #}
    {% for sex, base in [('male', 220), ('female', 420)] %}
    {% for start in range(0, 75, 5) %}
    max(population) filter (where item_code = '{{ "%04d" | format(base + 10 * loop.index0) }}') as {{ sex }}_{{ start }}_{{ start + 4 }},
    {% endfor %}
    max(population) filter (where item_code = '{{ "%04d" | format(base + 180) }}') as {{ sex }}_75_over,
    {% endfor %}
    -- 年齢不詳は総数から 15 歳未満・15〜64 歳・65 歳以上を引く
    max(population) filter (where item_code = '0010')
        - max(population) filter (where item_code = '0170')
        - max(population) filter (where item_code = '0180')
        - max(population) filter (where item_code = '0190') as age_unknown,
    secrecy
from small_area
left join age using (key_code)
group by key_code, city_code, longitude, latitude, mesh_250m_code, secrecy
-- 小さいパーティションから書き出し、各ファイル内を 250m メッシュ順にする
order by count(*) over (partition by mesh_80km_code), mesh_250m_code, key_code
