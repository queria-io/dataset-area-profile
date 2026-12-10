{# 町丁目ごとの災害の想定区域と都市計画の列 (macros/hazard_zoning.sql)。profile_indicators_by_small_area が読む。
   範囲は町丁目の境界、距離は代表点から測る。
   profile_indicators_by_small_area は Parquet の並びを保つために 1 スレッドで書くので、重い重なりの計算はここで
   複数のスレッドで先に済ませる。公開しない途中の表なので、DuckLake ではなくビルドの間だけある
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
        key_code as unit_id,
        prefecture_code,
        prefecture_code || city_code as city_code,
        centroid_longitude as longitude,
        centroid_latitude as latitude,
        geometry
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
    -- skip_hazard が true のときは行を渡さず、災害と都市計画の列を空にする（重い計算を飛ばす）
    {% if var('skip_hazard', false) %}and false{% endif %}
),

{{ hazard_zoning_ctes('hz_input') }}

{{ hazard_zoning_columns('hz_input') }}
