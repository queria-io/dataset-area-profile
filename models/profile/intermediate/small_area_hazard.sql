{# 町丁目ごとの災害の想定区域と都市計画の列 (macros/hazard_zoning.sql)。profile_indicators_by_small_area が読む。
   範囲は町丁目の境界、距離は代表点から測る。
   profile_indicators_by_small_area は Parquet の並びを保つために 1 スレッドで書くので、重い重なりの計算はここで
   複数のスレッドで先に済ませる。公開しない途中の表なので、DuckLake ではなくビルドの間だけ使う
   ファイル (profiles.yml の scratch) に置く #}

{{ config(
    materialized='build_table',
    database='scratch',
    schema='main',
    pre_hook=hazard_overlap_hooks('scratch.main.small_area_hazard_unit', 'scratch.main.small_area_hazard_overlap'),
    post_hook=hazard_overlap_post_hooks('scratch.main.small_area_hazard_overlap'),
) }}

-- フックが読む表: {{ ref('hazard_zone') }}

with {{ hazard_zoning_ctes(ref('small_area_hazard_unit'), 'scratch.main.small_area_hazard_overlap') }}

{{ hazard_zoning_columns() }}
