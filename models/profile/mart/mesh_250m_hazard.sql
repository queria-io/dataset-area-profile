{# 250m メッシュごとの災害の想定区域と都市計画の列 (macros/hazard_zoning.sql)。profile_indicators_by_mesh_250m が読む。
   範囲はメッシュの四角形、距離はメッシュの中心から測る。公開しない途中の表なので、ビルドの間だけある
   メモリ上のデータベースに置く #}

{{ config(
    materialized='table',
    database='memory',
    schema='main',
    pre_hook=[
        "SET threads = 2",
        "SET memory_limit = '6GB'",
        "SET preserve_insertion_order = false",
    ],
    post_hook=[
        "RESET threads",
        "RESET memory_limit",
        "RESET preserve_insertion_order",
    ],
) }}

with hz_input as (
    select
        mesh_code as unit_id,
        prefecture_code,
        city_code,
        longitude,
        latitude,
        -- 中心から緯度 3.75 秒 (1/960 度)・経度 5.625 秒 (1/640 度)
        st_makeenvelope(longitude - 1 / 640.0, latitude - 1 / 960.0, longitude + 1 / 640.0, latitude + 1 / 960.0) as geometry
    from {{ ref('mesh_250m_base') }}
    -- skip_hazard が true のときは行を渡さず、災害と都市計画の列を空にする（重い計算を飛ばす）
    {% if var('skip_hazard', false) %}where false{% endif %}
),

{{ hazard_zoning_ctes('hz_input') }}

{{ hazard_zoning_columns('hz_input') }}
