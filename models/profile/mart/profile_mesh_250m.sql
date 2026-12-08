{{ config(alias='mesh_250m') }}

{# 250m メッシュ (4 分の 1 地域メッシュ) ごとのよく使う指標を 1 行に並べた表。1 行が、令和2年国勢調査の
   250m メッシュ統計に人口か世帯のあるメッシュか、店舗・施設のあるメッシュ 1 つ。
   到達圏や描いた範囲の値を、重なる面積で按分して数えるときに読む。
   国勢調査の元の表は区分 × 値の縦長なので、区分を横に並べる #}

with census as (
    select
        mesh_code,
        -- 秘匿 (cat02 = 3) のメッシュは年齢や世帯の種類などの内訳が 0 で、人数は合算先のメッシュに含まれる。
        -- 人口・男女別人口・世帯数・一般世帯数は秘匿でも入る
        bool_or(cat02 = '3') as is_suppressed,
        -- 合算 (cat02 = 2) のメッシュは、内訳に秘匿のメッシュの人数を含む
        bool_or(cat02 = '2') as is_merged,
        sum(value) filter (where cat01 = '0010') as census_population,
        sum(value) filter (where cat01 = '0020') as census_population_male,
        sum(value) filter (where cat01 = '0030') as census_population_female,
        sum(value) filter (where cat01 = '0040') as census_population_under_15,
        sum(value) filter (where cat01 = '0050') as census_population_under_15_male,
        sum(value) filter (where cat01 = '0060') as census_population_under_15_female,
        sum(value) filter (where cat01 = '0100') as census_population_15_64,
        sum(value) filter (where cat01 = '0110') as census_population_15_64_male,
        sum(value) filter (where cat01 = '0120') as census_population_15_64_female,
        sum(value) filter (where cat01 = '0190') as census_population_65_over,
        sum(value) filter (where cat01 = '0200') as census_population_65_over_male,
        sum(value) filter (where cat01 = '0210') as census_population_65_over_female,
        sum(value) filter (where cat01 = '0220') as census_population_75_over,
        sum(value) filter (where cat01 = '0230') as census_population_75_over_male,
        sum(value) filter (where cat01 = '0240') as census_population_75_over_female,
        sum(value) filter (where cat01 = '0250') as census_population_85_over,
        sum(value) filter (where cat01 = '0260') as census_population_85_over_male,
        sum(value) filter (where cat01 = '0270') as census_population_85_over_female,
        sum(value) filter (where cat01 = '0280') as census_population_95_over,
        sum(value) filter (where cat01 = '0290') as census_population_95_over_male,
        sum(value) filter (where cat01 = '0300') as census_population_95_over_female,
        sum(value) filter (where cat01 = '0310') as census_foreign_population,
        sum(value) filter (where cat01 = '0340') as census_households,
        sum(value) filter (where cat01 = '0350') as census_general_households,
        sum(value) filter (where cat01 = '0360') as census_households_1_person,
        sum(value) filter (where cat01 = '0370') as census_households_2_person,
        sum(value) filter (where cat01 = '0380') as census_households_3_person,
        sum(value) filter (where cat01 = '0390') as census_households_4_person,
        sum(value) filter (where cat01 = '0400') as census_households_5_person,
        sum(value) filter (where cat01 = '0410') as census_households_6_person,
        sum(value) filter (where cat01 = '0420') as census_households_7_over_person,
        sum(value) filter (where cat01 = '0440') as census_nuclear_family_households,
        sum(value) filter (where cat01 = '0460') as census_households_with_under_6,
        sum(value) filter (where cat01 = '0470') as census_households_with_65_over,
        sum(value) filter (where cat01 = '0490') as census_elderly_single_households,
        sum(value) filter (where cat01 = '0500') as census_elderly_couple_households
    from {{ ref('stg_e_stat_census_population_mesh_250m') }}
    where cat01 in ('0010', '0020', '0030', '0040', '0050', '0060', '0100', '0110', '0120', '0190', '0200', '0210', '0220', '0230', '0240', '0250', '0260', '0270', '0280', '0290', '0300', '0310', '0340', '0350', '0360', '0370', '0380', '0390', '0400', '0410', '0420', '0440', '0460', '0470', '0490', '0500')
    group by mesh_code
),

-- 店舗・施設をメッシュに入れる (macros/mesh_250m_code.sql)
facility as (
    select
        {{ mesh_250m_code('longitude', 'latitude') }} as mesh_code,
        count(*) as facility_count,
        count(*) filter (where {{ facility_category('industry_code') }} = 'food') as food_count,
        count(*) filter (where {{ facility_category('industry_code') }} = 'grocery') as grocery_count,
        count(*) filter (where {{ facility_category('industry_code') }} = 'shopping') as shopping_count,
        count(*) filter (where {{ facility_category('industry_code') }} = 'medical') as medical_count,
        count(*) filter (where {{ facility_category('industry_code') }} = 'education') as education_count
    from {{ ref('place_industry') }}
    where latitude between 20 and 46 and longitude between 122 and 154
    group by all
),

mesh as (
    select mesh_code from census
    union
    select mesh_code from facility
),

profile as materialized (
    select
        m.mesh_code,
        substr(m.mesh_code, 1, 8) as mesh_1km_code,
        -- 500m メッシュ (2 分の 1 地域メッシュ) は 250m メッシュの上 9 桁
        substr(m.mesh_code, 1, 9) as mesh_500m_code,
        substr(m.mesh_code, 1, 4) as mesh1_code,
        -- メッシュの中心。南西端は緯度 1 次 40 分・2 次 5 分・3 次 30 秒・500m 15 秒・250m 7.5 秒、
        -- 経度 1 次 1 度・2 次 7 分 30 秒・3 次 45 秒・500m 22.5 秒・250m 11.25 秒。
        -- 500m・250m の位置は 1=南西 2=南東 3=北西 4=北東
        round(
            cast(substr(m.mesh_code, 1, 2) as integer) / 1.5
            + cast(substr(m.mesh_code, 5, 1) as integer) / 12.0
            + cast(substr(m.mesh_code, 7, 1) as integer) / 120.0
            + (cast(substr(m.mesh_code, 9, 1) as integer) > 2)::integer / 240.0
            + (cast(substr(m.mesh_code, 10, 1) as integer) > 2)::integer / 480.0
            + 1 / 960.0,
            6
        ) as latitude,
        round(
            100 + cast(substr(m.mesh_code, 3, 2) as integer)
            + cast(substr(m.mesh_code, 6, 1) as integer) / 8.0
            + cast(substr(m.mesh_code, 8, 1) as integer) / 80.0
            + (cast(substr(m.mesh_code, 9, 1) as integer) % 2 = 0)::integer / 160.0
            + (cast(substr(m.mesh_code, 10, 1) as integer) % 2 = 0)::integer / 320.0
            + 1 / 640.0,
            6
        ) as longitude,
        cast(c.census_population as bigint) as census_population,
        cast(c.census_population_male as bigint) as census_population_male,
        cast(c.census_population_female as bigint) as census_population_female,
        cast(if(c.is_suppressed, null, c.census_population_under_15) as bigint) as census_population_under_15,
        cast(if(c.is_suppressed, null, c.census_population_under_15_male) as bigint) as census_population_under_15_male,
        cast(if(c.is_suppressed, null, c.census_population_under_15_female) as bigint) as census_population_under_15_female,
        cast(if(c.is_suppressed, null, c.census_population_15_64) as bigint) as census_population_15_64,
        cast(if(c.is_suppressed, null, c.census_population_15_64_male) as bigint) as census_population_15_64_male,
        cast(if(c.is_suppressed, null, c.census_population_15_64_female) as bigint) as census_population_15_64_female,
        cast(if(c.is_suppressed, null, c.census_population_65_over) as bigint) as census_population_65_over,
        cast(if(c.is_suppressed, null, c.census_population_65_over_male) as bigint) as census_population_65_over_male,
        cast(if(c.is_suppressed, null, c.census_population_65_over_female) as bigint) as census_population_65_over_female,
        cast(if(c.is_suppressed, null, c.census_population_75_over) as bigint) as census_population_75_over,
        cast(if(c.is_suppressed, null, c.census_population_75_over_male) as bigint) as census_population_75_over_male,
        cast(if(c.is_suppressed, null, c.census_population_75_over_female) as bigint) as census_population_75_over_female,
        cast(if(c.is_suppressed, null, c.census_population_85_over) as bigint) as census_population_85_over,
        cast(if(c.is_suppressed, null, c.census_population_85_over_male) as bigint) as census_population_85_over_male,
        cast(if(c.is_suppressed, null, c.census_population_85_over_female) as bigint) as census_population_85_over_female,
        cast(if(c.is_suppressed, null, c.census_population_95_over) as bigint) as census_population_95_over,
        cast(if(c.is_suppressed, null, c.census_population_95_over_male) as bigint) as census_population_95_over_male,
        cast(if(c.is_suppressed, null, c.census_population_95_over_female) as bigint) as census_population_95_over_female,
        cast(if(c.is_suppressed, null, c.census_foreign_population) as bigint) as census_foreign_population,
        cast(c.census_households as bigint) as census_households,
        cast(c.census_general_households as bigint) as census_general_households,
        cast(if(c.is_suppressed, null, c.census_households_1_person) as bigint) as census_households_1_person,
        cast(if(c.is_suppressed, null, c.census_households_2_person) as bigint) as census_households_2_person,
        cast(if(c.is_suppressed, null, c.census_households_3_person) as bigint) as census_households_3_person,
        cast(if(c.is_suppressed, null, c.census_households_4_person) as bigint) as census_households_4_person,
        cast(if(c.is_suppressed, null, c.census_households_5_person) as bigint) as census_households_5_person,
        cast(if(c.is_suppressed, null, c.census_households_6_person) as bigint) as census_households_6_person,
        cast(if(c.is_suppressed, null, c.census_households_7_over_person) as bigint) as census_households_7_over_person,
        cast(if(c.is_suppressed, null, c.census_nuclear_family_households) as bigint) as census_nuclear_family_households,
        cast(if(c.is_suppressed, null, c.census_households_with_under_6) as bigint) as census_households_with_under_6,
        cast(if(c.is_suppressed, null, c.census_households_with_65_over) as bigint) as census_households_with_65_over,
        cast(if(c.is_suppressed, null, c.census_elderly_single_households) as bigint) as census_elderly_single_households,
        cast(if(c.is_suppressed, null, c.census_elderly_couple_households) as bigint) as census_elderly_couple_households,
        -- 分母は年齢の分かる人 (3 区分の合計)。町丁目の表と同じ
        if(c.is_suppressed, null,
            round(100.0 * c.census_population_65_over
                / nullif(c.census_population_under_15 + c.census_population_15_64 + c.census_population_65_over, 0), 1)) as census_aged_65_over_rate,
        c.is_suppressed,
        c.is_merged,
        coalesce(f.facility_count, 0) as facility_count,
        coalesce(f.food_count, 0) as food_count,
        coalesce(f.grocery_count, 0) as grocery_count,
        coalesce(f.shopping_count, 0) as shopping_count,
        coalesce(f.medical_count, 0) as medical_count,
        coalesce(f.education_count, 0) as education_count
    from mesh m
    left join census c using (mesh_code)
    left join facility f using (mesh_code)
),

-- メッシュの市区町村 (政令指定都市は区)。メッシュの中心を含む町丁目の市区町村にする。
-- 海岸などで中心がどの町丁目にも入らないメッシュは、重なる面積の一番大きい町丁目の市区町村にする。
-- どの町丁目とも重ならないメッシュは NULL
small_area as materialized (
    select prefecture_code, prefecture_code || city_code as city_code, geometry
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
),

center_area as (
    select p.mesh_code, s.prefecture_code, s.city_code
    from profile p
    join small_area s on st_contains(s.geometry, st_point(p.longitude, p.latitude))
    qualify row_number() over (partition by p.mesh_code order by s.city_code) = 1
),

-- メッシュの四角形。中心から緯度 3.75 秒 (1/960 度)・経度 5.625 秒 (1/640 度)
outside as (
    select
        mesh_code,
        st_makeenvelope(longitude - 1 / 640.0, latitude - 1 / 960.0, longitude + 1 / 640.0, latitude + 1 / 960.0) as square
    from profile
    anti join center_area using (mesh_code)
),

edge_area as (
    select o.mesh_code, s.prefecture_code, s.city_code
    from outside o
    join small_area s on st_intersects(s.geometry, o.square)
    qualify row_number() over (
        partition by o.mesh_code
        order by st_area(st_intersection(s.geometry, o.square)) desc, s.city_code
    ) = 1
),

mesh_area as (
    select * from center_area
    union all
    select * from edge_area
),

with_area as (
    select
        p.mesh_code,
        p.mesh_1km_code,
        p.mesh_500m_code,
        p.mesh1_code,
        a.prefecture_code,
        a.city_code,
        p.* exclude (mesh_code, mesh_1km_code, mesh_500m_code, mesh1_code)
    from profile p
    left join mesh_area a using (mesh_code)
),

-- 災害の想定区域と都市計画 (macros/hazard_zoning.sql)。範囲はメッシュの四角形、距離はメッシュの中心から測る
hz_input as (
    select
        mesh_code as unit_id,
        prefecture_code,
        city_code,
        longitude,
        latitude,
        st_makeenvelope(longitude - 1 / 640.0, latitude - 1 / 960.0, longitude + 1 / 640.0, latitude + 1 / 960.0) as geometry
    from with_area
),

{{ hazard_zoning_ctes('hz_input') }},

hazard as (
{{ hazard_zoning_columns('hz_input') }}
),

with_hazard as (
    select w.*, h.* exclude (unit_id)
    from with_area w
    left join hazard h on h.unit_id = w.mesh_code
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
from with_hazard
order by mesh_code
