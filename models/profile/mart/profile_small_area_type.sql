{{ config(alias='small_area_type') }}

{# 町丁目の地域類型。1 行が町丁目 1 つ。
   reference/area_type/<モデル>.json (scripts/fit_area_type.py が fit したもの) を読み、
   profile_area_type_features の指標から類型ごとの確率を出す (scikit-learn の predict_proba と同じ計算)。

   1. 指標を標準化し (平均を引いて標準偏差で割る)、主成分の係数を掛けて k 個の主成分にする
   2. 大分類ごとに、混合ガウスモデルの対数尤度 log w + log N(z | μ, Σ) を出し、確率にする (softmax)。
      Σ の逆行列のコレスキー分解 L から y = (z − μ) L とし、log N = −(k log 2π + Σ y²) / 2 + Σ log diag(L)
   3. 大分類の中の類型も同じ計算で確率にし、類型の確率 = 大分類の確率 × 大分類の中の確率 とする
   入力の揃わない町丁目 (人口 50 人未満・秘匿など) は行が無い #}

with model as (
    select * from read_json('reference/area_type/{{ var("area_type_model") }}.json', maximum_object_size = 104857600)
),

feature as (
    select f.idx, f.feature.name as name, f.feature.mean as mean, f.feature.scale as scale
    from model, unnest(model.features) with ordinality as f(feature, idx)
),

component as (
    select c.idx as component, c.coefs
    from model, unnest(model.components) with ordinality as c(coefs, idx)
),

-- 主成分。z は標準化した指標、pc は主成分の値を主成分の順に並べたリスト
pc as (
    select key_code, list(value order by component) as z
    from (
        select x.key_code, c.component, sum((x.value - f.mean) / f.scale * c.coefs[f.idx]) as value
        from {{ ref('profile_area_type_features') }} x
        join feature f on f.name = x.feature
        cross join component c
        group by all
    )
    group by key_code
),

gaussian as (
    select g.gaussian.id as "group", null::integer as "type", g.gaussian.weight, g.gaussian.mean, g.gaussian.precisions_cholesky as l
    from model, unnest(model.groups) as g(gaussian)
    union all
    select t.gaussian."group", t.gaussian.id, t.gaussian.weight, t.gaussian.mean, t.gaussian.precisions_cholesky
    from model, unnest(model.types) as t(gaussian)
),

-- 町丁目 × 正規分布ごとの log w + log N(z | μ, Σ)
score as (
    select
        p.key_code,
        g."group",
        g."type",
        ln(g.weight)
            - (len(p.z) * ln(2 * pi())
               + list_sum(list_transform(
                   range(1, len(p.z) + 1),
                   j -> list_sum(list_transform(range(1, len(p.z) + 1), i -> (p.z[i] - g.mean[i]) * g.l[i][j])) ** 2
               ))) / 2
            + list_sum(list_transform(range(1, len(p.z) + 1), i -> ln(g.l[i][i]))) as log_likelihood
    from pc p
    cross join gaussian g
),

-- 大分類の確率と、大分類の中の類型の確率 (どちらも softmax)。類型の確率はその積
group_probability as (
    select key_code, "group", e / sum(e) over (partition by key_code) as p
    from (
        select key_code, "group", exp(log_likelihood - max(log_likelihood) over (partition by key_code)) as e
        from score
        where "type" is null
    )
),

type_probability as (
    select t.key_code, t."type", g.p * t.e / sum(t.e) over (partition by t.key_code, t."group") as p
    from (
        select key_code, "group", "type", exp(log_likelihood - max(log_likelihood) over (partition by key_code, "group")) as e
        from score
        where "type" is not null
    ) t
    join group_probability g on g.key_code = t.key_code and g."group" = t."group"
),

ranked as (
    select key_code, "type", p, row_number() over (partition by key_code order by p desc, "type") as rank
    from type_probability
),

type_name as (
    select t.gaussian.id as "type", t.gaussian."group" as "group", coalesce(t.gaussian.name::varchar, t.gaussian.label) as name
    from model, unnest(model.types) as t(gaussian)
)

select
    s.key_code,
    s.prefecture_code,
    (select name from model) as area_type_model,
    first.type as area_type,
    n.group as area_type_group,
    n.name as area_type_name,
    round(first.p, 6) as area_type_probability,
    second.type as area_type_second,
    n2.name as area_type_second_name,
    round(second.p, 6) as area_type_second_probability
from {{ ref('profile_small_area') }} s
join ranked first on first.key_code = s.key_code and first.rank = 1
join ranked second on second.key_code = s.key_code and second.rank = 2
join type_name n on n.type = first.type
join type_name n2 on n2.type = second.type
order by s.key_code
