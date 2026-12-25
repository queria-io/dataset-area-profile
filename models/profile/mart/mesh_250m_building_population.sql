{{ config(
    materialized='build_table',
    database='memory',
    schema='main',
) }}

{# 250m メッシュの人口が、メッシュの中の 16 マス (macros/mesh_62m_code.sql) にどう分かれるか。
   建物ごとの推計人口 (population_estimates) をマスごとに足し、メッシュの合計で割る。合計が 1 になる割合で、人数は持たない。
   範囲の端のメッシュの人口を、面積でなく住宅のある位置で分けるときに読む。推計人口のある建物が無いメッシュは行が無い。
   公開しない途中の表なので、mesh_250m_base と同じくメモリ上のデータベースに置く #}

with cell as (
    select
        mesh_code,
        {{ mesh_62m_cell('longitude', 'latitude') }} as cell,
        sum(population_exact) as population
    from {{ ref('stg_population_estimates_population_by_building') }}
    where population_exact > 0
    group by all
)

select
    mesh_code,
    {%- for cell in mesh_62m_cells() %}
    round(coalesce(sum(population) filter (where cell = '{{ cell }}'), 0) / sum(population), 3) as building_population_share_{{ cell }}{{ ',' if not loop.last }}
    {%- endfor %}
from cell
group by mesh_code
