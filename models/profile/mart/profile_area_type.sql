{{ config(alias='area_type') }}

{# 地域類型の一覧。1 行が類型 1 つ。名前と、全国平均より多い・少ない指標と、当てはまる町丁目の数。
   類型の番号はモデル (area_type_model) の中でだけ意味を持つ。モデルを作り直すと番号の並びが変わることがある #}

with model as (
    select * from read_json('reference/area_type/{{ var("area_type_model") }}.json', maximum_object_size = 104857600)
),

type as (
    select t.*
    from model, unnest(model.types) as u(t)
),

counted as (
    select s.area_type, count(*) as small_areas, sum(a.population) as population
    from {{ ref('profile_small_area_type') }} s
    join {{ ref('profile_small_area') }} a using (key_code)
    group by s.area_type
)

select
    (select name from model) as area_type_model,
    t.id as area_type,
    t."group" as area_type_group,
    coalesce(t.name::varchar, t.label) as name,
    t.label,
    list_transform(t.high, h -> h.label) as high_features,
    list_transform(t.low, h -> h.label) as low_features,
    t.high,
    t.low,
    coalesce(c.small_areas, 0) as small_areas,
    coalesce(c.population, 0) as population
from type t
left join counted c on c.area_type = t.id
order by t.id
