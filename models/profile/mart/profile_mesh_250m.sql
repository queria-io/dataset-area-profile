{{ config(alias='mesh_250m') }}

{# 250m メッシュ (4 分の 1 地域メッシュ) ごとのよく使う指標を 1 行に並べた表。1 行が令和2年国勢調査の
   250m メッシュ統計に人口か世帯のあるメッシュ 1 つ。到達圏や描いた範囲の人口を、重なる面積で按分して
   数えるときに読む。元の表は区分 × 値の縦長なので、よく使う区分だけを横に並べる #}

with cell as (
    select
        mesh_code,
        any_value(mesh_1km_code) as mesh_1km_code,
        any_value(mesh1_code) as mesh1_code,
        -- 秘匿 (cat02 = 3) のメッシュは内訳が 0 で、人数は合算先のメッシュに含まれる。総数は秘匿でも入る
        bool_or(cat02 = '3') as is_suppressed,
        -- 合算 (cat02 = 2) のメッシュは、内訳に秘匿のメッシュの人数を含む
        bool_or(cat02 = '2') as is_merged,
        sum(value) filter (where cat01 = '0010') as population,
        sum(value) filter (where cat01 = '0040') as under_15,
        sum(value) filter (where cat01 = '0100') as age_15_64,
        sum(value) filter (where cat01 = '0190') as age_65_over,
        sum(value) filter (where cat01 = '0220') as age_75_over,
        sum(value) filter (where cat01 = '0310') as foreign_population,
        sum(value) filter (where cat01 = '0340') as households
    from {{ ref('stg_e_stat_census_population_mesh_250m') }}
    where cat01 in ('0010', '0040', '0100', '0190', '0220', '0310', '0340')
    group by mesh_code
)

select
    mesh_code,
    mesh_1km_code,
    -- 500m メッシュ (2 分の 1 地域メッシュ) は 250m メッシュの上 9 桁
    substr(mesh_code, 1, 9) as mesh_500m_code,
    mesh1_code,
    -- メッシュの中心。南西端は緯度 1 次 40 分・2 次 5 分・3 次 30 秒・500m 15 秒・250m 7.5 秒、
    -- 経度 1 次 1 度・2 次 7 分 30 秒・3 次 45 秒・500m 22.5 秒・250m 11.25 秒。
    -- 500m・250m の位置は 1=南西 2=南東 3=北西 4=北東
    round(
        cast(substr(mesh_code, 1, 2) as integer) / 1.5
        + cast(substr(mesh_code, 5, 1) as integer) / 12.0
        + cast(substr(mesh_code, 7, 1) as integer) / 120.0
        + (cast(substr(mesh_code, 9, 1) as integer) > 2)::integer / 240.0
        + (cast(substr(mesh_code, 10, 1) as integer) > 2)::integer / 480.0
        + 1 / 960.0,
        6
    ) as latitude,
    round(
        100 + cast(substr(mesh_code, 3, 2) as integer)
        + cast(substr(mesh_code, 6, 1) as integer) / 8.0
        + cast(substr(mesh_code, 8, 1) as integer) / 80.0
        + (cast(substr(mesh_code, 9, 1) as integer) % 2 = 0)::integer / 160.0
        + (cast(substr(mesh_code, 10, 1) as integer) % 2 = 0)::integer / 320.0
        + 1 / 640.0,
        6
    ) as longitude,
    cast(population as bigint) as census_population,
    cast(households as bigint) as census_households,
    cast(if(is_suppressed, null, under_15) as bigint) as census_population_under_15,
    cast(if(is_suppressed, null, age_15_64) as bigint) as census_population_15_64,
    cast(if(is_suppressed, null, age_65_over) as bigint) as census_population_65_over,
    cast(if(is_suppressed, null, age_75_over) as bigint) as census_population_75_over,
    cast(if(is_suppressed, null, foreign_population) as bigint) as census_foreign_population,
    -- 分母は年齢の分かる人 (3 区分の合計)。町丁目の表と同じ
    if(is_suppressed, null,
        round(100.0 * age_65_over / nullif(under_15 + age_15_64 + age_65_over, 0), 1)) as census_aged_65_over_rate,
    is_suppressed,
    is_merged
from cell
order by mesh_code
