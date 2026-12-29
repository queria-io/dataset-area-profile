{{ config(
    materialized='build_table',
    database='memory',
    schema='main',
) }}

{# 250m メッシュの人口が、メッシュの中の 16 マス (macros/mesh_62m_code.sql) にどう分かれるか。
   建物ごとの推計人口 (population_estimates、国勢調査と同じ 2020 年) をマスごとに足し、メッシュの合計で割る。合計が 1 になる割合で、人数は持たない。
   推計人口が 10 人未満の建物は 1 棟の人数が公開されていない (suppressed) ので、メッシュの合計から人数の分かる建物を引いた残りを、
   延床面積の平方根の比で分ける。大きい建物ほど人は多いが、面積に比例するほどは増えないため。
   範囲の端のメッシュの人口を、面積でなく住宅のある位置で分けるときに読む。推計人口のある建物が無いメッシュは行が無い。
   公開しない途中の表なので、mesh_250m_base と同じくメモリ上のデータベースに置く #}

with cell as (
    select
        mesh_code,
        {{ mesh_62m_cell('longitude', 'latitude') }} as cell,
        coalesce(sum(population_exact), 0) as known,
        coalesce(sum(sqrt(floor_area_m2)) filter (where suppressed), 0) as hidden_weight
    from {{ ref('stg_population_estimates_population_by_building') }}
    where year = 2020 and (suppressed or population_exact > 0)
    group by all
),

estimated as (
    select
        c.mesh_code,
        c.cell,
        c.known + coalesce(
            greatest(m.population - sum(c.known) over mesh, 0)
            * c.hidden_weight / nullif(sum(c.hidden_weight) over mesh, 0),
            0
        ) as population
    from cell c
    join {{ ref('stg_population_estimates_population_by_mesh_250m') }} m
        on m.mesh_code = c.mesh_code and m.year = 2020
    window mesh as (partition by c.mesh_code)
)

select
    mesh_code,
    {%- for cell in mesh_62m_cells() %}
    round(coalesce(sum(population) filter (where cell = '{{ cell }}'), 0) / sum(population), 3) as building_population_share_{{ cell }}{{ ',' if not loop.last }}
    {%- endfor %}
from estimated
group by mesh_code
having sum(population) > 0
