{{ config(alias='area_type_model') }}

{# 地域類型のモデル。1 行がモデル 1 つ。モデルの JSON (fit の結果) はこのデータセットのアセットとして入れ、
   sha256 で取得できる (main.py が data/assets に写す)。同じ JSON と profile_area_type_features の指標から、
   SQL か Python で同じ predict を再現できる #}

with model as (
    select * from read_json('reference/area_type/{{ var("area_type_model") }}.json', maximum_object_size = 104857600)
),

file as (
    select sha256(content) as sha256, octet_length(encode(content)) as bytes
    from read_text('reference/area_type/{{ var("area_type_model") }}.json')
)

select
    m.name as area_type_model,
    m.census_year,
    cast(m.fitted_at as timestamp) as fitted_at,
    m.method,
    m.small_areas,
    len(m.features) as features,
    len(m.components) as components,
    m.explained_variance_ratio,
    len(m.groups) as groups,
    len(m.types) as types,
    m.evaluation.group_stability_ari,
    m.evaluation.residential_land_price_eta2,
    m.evaluation.median_probability,
    f.sha256,
    f.bytes,
    'application/json' as media_type
from model m, file f
