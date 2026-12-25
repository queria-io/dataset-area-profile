{# 250m メッシュ (4 分の 1 地域メッシュ) ごとのよく使う指標を 1 行に並べた表。指標は mesh_250m_base、
   災害の想定区域と都市計画は mesh_250m_hazard、メッシュの中の人口の分かれ方は mesh_250m_building_population で先に計算してあり、ここでは並べてパーセンタイルを付けて書く #}

with joined as (
    select b.*, h.* exclude (unit_id), s.* exclude (mesh_code)
    from {{ ref('mesh_250m_base') }} b
    left join {{ ref('mesh_250m_hazard') }} h on h.unit_id = b.mesh_code
    left join {{ ref('mesh_250m_building_population') }} s on s.mesh_code = b.mesh_code
)

-- 主な指標の、全国・都道府県・市区町村の中のパーセンタイル (macros/percentile.sql)。
-- 人口と高齢化率は国勢調査のメッシュの中で、施設の件数は表のすべてのメッシュ (人口か施設のあるメッシュ) の中で比較する
select
    *,
    {{ percentile_columns([
        'census_population',
        'census_aged_65_over_rate',
        'facility_count',
    ]) }}
from joined
order by mesh_code
