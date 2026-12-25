{# 市区町村ごとの 250m メッシュ (4 分の 1 地域メッシュ) の一覧。1 行が市区町村とメッシュの組 1 つ。
   メッシュの中心が入る町丁目 (国勢調査の小地域、令和2年の境界) の市区町村に、メッシュをまるごと入れる。
   中心がどの町丁目にも入らないメッシュは、重なる面積の一番大きい町丁目の市区町村に入れる。
   政令指定都市の区と東京都の特別区のメッシュは、親の市と特別区部 (13100) の行も持つ。
   市区町村の範囲で 250m メッシュの値を数えるときに、市区町村コードからメッシュを引く。city_code の順に並べる #}

with mesh as (
    select mesh_code, longitude, latitude
    from {{ ref('profile_indicators_by_mesh_250m') }}
),

small_area as (
    select prefecture_code || city_code as city_code, geometry
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
),

-- 中心が入る町丁目の市区町村。境界の重なる所で 2 つに入るメッシュは、市区町村コードの小さいほうに入れる
by_center as (
    select m.mesh_code, s.city_code
    from mesh m
    join small_area s on st_contains(s.geometry, st_point(m.longitude, m.latitude))
    qualify row_number() over (partition by m.mesh_code order by s.city_code) = 1
),

-- 中心が海や湖の上にあって町丁目に入らないメッシュは、メッシュの範囲と重なる面積の一番大きい町丁目の市区町村に入れる。
-- 250m メッシュは経度 11.25 秒・緯度 7.5 秒 (1/320 度・1/480 度) の四角
by_overlap as (
    select m.mesh_code, s.city_code
    from mesh m
    join small_area s
        on st_intersects(
            s.geometry,
            st_makeenvelope(m.longitude - 1 / 640, m.latitude - 1 / 960, m.longitude + 1 / 640, m.latitude + 1 / 960)
        )
    where m.mesh_code not in (select mesh_code from by_center)
    qualify row_number() over (
        partition by m.mesh_code
        order by st_area(st_intersection(
            s.geometry,
            st_makeenvelope(m.longitude - 1 / 640, m.latitude - 1 / 960, m.longitude + 1 / 640, m.latitude + 1 / 960)
        )) desc, s.city_code
    ) = 1
),

located as (
    select * from by_center
    union all
    select * from by_overlap
),

-- 町丁目は令和2年の境界なので、区から親の市への対応も令和2年国勢調査のものを使う
-- (浜松市は 2024 年に区を 7 つから 3 つに再編したので、令和7年の区のコードでは親の市を引けない)
ward as (
    select distinct area_code as city_code, parent_area as parent_code
    from {{ ref('stg_e_stat_census_municipality_daytime_population') }}
    where area_level = 'ward'
)

select city_code, mesh_code from located
union
select w.parent_code, l.mesh_code
from located l
join ward w using (city_code)
order by city_code, mesh_code
