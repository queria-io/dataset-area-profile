{# 250m メッシュごとの災害の想定区域と都市計画の列 (macros/hazard_zoning.sql)。profile_indicators_by_mesh_250m が読む。
   範囲はメッシュの四角形、距離はメッシュの中心から測る。公開しない途中の表なので、ビルドの間だけある
   メモリ上のデータベースに置く #}

{{ config(
    materialized='build_table',
    database='memory',
    schema='main',
    pre_hook=hazard_overlap_hooks('memory.main.mesh_250m_hazard_unit', 'memory.main.mesh_250m_hazard_overlap'),
    post_hook=hazard_overlap_post_hooks('memory.main.mesh_250m_hazard_overlap'),
) }}

-- フックが読む表: {{ ref('hazard_zone') }}

with {{ hazard_zoning_ctes(ref('mesh_250m_hazard_unit'), 'memory.main.mesh_250m_hazard_overlap') }}

{{ hazard_zoning_columns() }}
