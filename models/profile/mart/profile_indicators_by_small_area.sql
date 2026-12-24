{# 町丁目ごとのよく使う指標を 1 行に並べた表。1 行が国勢調査の小地域 (e_stat.boundary.small_area_boundaries) 1 つ。
   元のデータセットは縦長 (区分 × 値) や地点 1 件 1 行で持っているので、町丁目どうしを比べたり
   地図で塗ったりするときに 1 回で引けるよう、よく使う数字だけを写して横に並べる。
   細かい区分が要るときは元のデータセットを読む #}

with small_area as materialized (
    select
        key_code,
        prefecture_code,
        prefecture,
        prefecture_code || city_code as city_code,
        city_and_county,
        area_name,
        centroid_longitude as longitude,
        centroid_latitude as latitude,
        area_m2,
        population,
        households,
        geometry
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
),

-- 年齢 4 区分。item_code の 0170〜0200 が総数の 15 歳未満・15〜64 歳・65 歳以上・75 歳以上。
-- 秘匿 (cat02 = 3) の町丁目は 0 が入る (実数は合算先の町丁目に含まれる) ので NULL にする
age as (
    select
        area_code as key_code,
        bool_or(cat02 = '3') as is_suppressed,
        sum(value) filter (where item_code = '0170') as under_15,
        sum(value) filter (where item_code = '0180') as age_15_64,
        sum(value) filter (where item_code = '0190') as age_65_over,
        sum(value) filter (where item_code = '0200') as age_75_over
    from {{ ref('stg_e_stat_census_small_area_age') }}
    where length(area_code) in (9, 11)
      and item_code in ('0170', '0180', '0190', '0200')
    group by area_code
),

-- 住民基本台帳。町丁目別の値を公開している自治体だけ。最新の調査期日
registry as (
    select key_code, reference_date, population, households
    from {{ ref('small_area_registry') }}
    qualify row_number() over (partition by key_code order by reference_date desc) = 1
),

-- 店舗・施設。種類は日本標準産業分類の中分類でまとめる (queria.io のエリア分析と同じ分け方)
place as (
    select * from {{ ref('place_industry') }}
    where not registry_unlisted
),

-- 位置で町丁目に入れる
place_area as (
    select s.key_code, p.industry_code
    from place p
    join small_area s on st_contains(s.geometry, st_point(p.longitude, p.latitude))
),

facility as (
    select
        key_code,
        count(*) as facility_count,
        count(*) filter (where industry_code in ('76', '77')) as food_count,
        count(*) filter (where industry_code in ('56', '58')) as grocery_count,
        count(*) filter (where industry_code in ('57', '59', '60')) as shopping_count,
        count(*) filter (where industry_code in ('83', '84', '85')) as medical_count,
        count(*) filter (where industry_code in ('81', '82')) as education_count
    from place_area
    group by key_code
),

-- 駅。乗降客数は路線ごとの駅に入っていて、乗り換え駅は束ねたコード (station_group_code) でまとめる。
-- 駅の位置と名前は最新の年の行から取る。駅なし (duplicate_code = 3、廃止された駅) は駅として扱わない。
-- この行には station_group_code の無いものがあり、まとめると全国の座標を平均した架空の駅ができる
station_year as (
    select max(year) as year
    from {{ ref('stg_nlftp_station_passenger') }}
    where passenger_count is not null
),

station_row as (
    select sp.*
    from {{ ref('stg_nlftp_station_passenger') }} sp
    join station_year y using (year)
    where sp.duplicate_code <> '3'
      and sp.station_group_code is not null
),

-- 乗降客数は路線の駅ごとに、値のある最新の年 (直近 3 年まで)。最新の年に記載の無い事業者があり、
-- 最新の年だけで足すと乗り換え駅の値が欠けたり駅ごと NULL になったりする。
-- 他の路線の駅に記載された行 (duplicate_code = 2) は二重に数えないよう除く
station_count as (
    select sp.station_group_code, sp.year, sp.passenger_count
    from {{ ref('stg_nlftp_station_passenger') }} sp
    where sp.passenger_count is not null
      and sp.duplicate_code = '1'
      and sp.year >= (select year - 2 from station_year)
      and sp.station_code in (select station_code from station_row)
    qualify row_number() over (partition by sp.station_code order by sp.year desc) = 1
),

station_group_count as (
    select station_group_code, sum(passenger_count)::bigint as passenger_count, max(year) as passenger_year
    from station_count
    group by station_group_code
),

station as materialized (
    select
        sr.station_group_code,
        min(sr.station_name) as station_name,
        avg(st_x(st_centroid(sr.geometry))) as longitude,
        avg(st_y(st_centroid(sr.geometry))) as latitude
    from station_row sr
    group by sr.station_group_code
),

-- 町丁目の代表点から直線距離 10 km 以内で一番近い駅。先に経緯度の箱で候補を絞る。
-- 箱は緯度 ±0.1 度 (約 11 km)・経度 ±0.15 度 (北緯 45.5 度でも約 11.7 km) で、10 km の円を含む
nearest_station as (
    select
        s.key_code,
        st.station_name,
        c.passenger_count,
        c.passenger_year,
        st_distance_sphere(st_point(s.latitude, s.longitude), st_point(st.latitude, st.longitude)) as distance_m
    from small_area s
    join station st
        on st.longitude between s.longitude - 0.15 and s.longitude + 0.15
       and st.latitude between s.latitude - 0.1 and s.latitude + 0.1
    left join station_group_count c on c.station_group_code = st.station_group_code
    where distance_m <= 10000
    qualify row_number() over (partition by s.key_code order by distance_m, st.station_group_code) = 1
),

-- 地価は住宅地・商業地それぞれ、町丁目ごとに値のある最新の年。地点の無くなった町に古い値が残らないよう、
-- 直近 3 年に限る。住宅地と商業地で最新の年が違う町丁目があるので、年は別々に持つ
land_price_row as (
    select key_code, year, residential_price_median_yen_per_m2 as residential_price_median, commercial_price_median_yen_per_m2 as commercial_price_median
    from {{ ref('stg_area_stats_land_price_small_area') }}
    where year >= (select max(year) - 2 from {{ ref('stg_area_stats_land_price_small_area') }})
),

land_price as (
    select
        key_code,
        max(year) filter (where residential_price_median is not null) as residential_price_year,
        arg_max(residential_price_median, year) filter (where residential_price_median is not null) as residential_price_median,
        max(year) filter (where commercial_price_median is not null) as commercial_price_year,
        arg_max(commercial_price_median, year) filter (where commercial_price_median is not null) as commercial_price_median
    from land_price_row
    group by key_code
),

profile as (
    select
        s.key_code,
        s.prefecture_code,
        s.prefecture,
        s.city_code,
        s.city_and_county,
        s.area_name,
        round(s.area_m2 / 1e6, 3) as area_km2,
        -- 人口と世帯は出典が分かるよう census_ を付ける (国勢調査)
        s.population as census_population,
        s.households as census_households,
        cast(round(s.population / nullif(s.area_m2 / 1e6, 0)) as bigint) as census_population_density,
        cast(a.under_15 as bigint) as census_population_under_15,
        cast(a.age_15_64 as bigint) as census_population_15_64,
        cast(a.age_65_over as bigint) as census_population_65_over,
        cast(a.age_75_over as bigint) as census_population_75_over,
        -- 分母は年齢の分かる人 (3 区分の合計)。国勢調査の高齢化率と同じ
        round(100.0 * a.age_65_over / nullif(a.under_15 + a.age_15_64 + a.age_65_over, 0), 1) as census_aged_65_over_rate,
        -- 住民基本台帳は公開している自治体の町丁目だけ。無い町丁目は NULL のままにし、国勢調査で埋めない
        cast(r.population as bigint) as registry_population,
        cast(r.households as bigint) as registry_households,
        r.reference_date as registry_date,
        coalesce(f.facility_count, 0) as facility_count,
        coalesce(f.food_count, 0) as food_count,
        coalesce(f.grocery_count, 0) as grocery_count,
        coalesce(f.shopping_count, 0) as shopping_count,
        coalesce(f.medical_count, 0) as medical_count,
        coalesce(f.education_count, 0) as education_count,
        ns.station_name as nearest_station_name,
        cast(round(ns.distance_m) as integer) as nearest_station_distance_m,
        ns.passenger_count as nearest_station_passenger_count,
        ns.passenger_year as station_passenger_year,
        lp.residential_price_year,
        lp.residential_price_median as residential_price_median_yen_per_m2,
        lp.commercial_price_year,
        lp.commercial_price_median as commercial_price_median_yen_per_m2
    from small_area s
    left join age a on a.key_code = s.key_code and not a.is_suppressed
    left join registry r on r.key_code = s.key_code
    left join facility f on f.key_code = s.key_code
    left join nearest_station ns on ns.key_code = s.key_code
    left join land_price lp on lp.key_code = s.key_code
),

-- 災害の想定区域と都市計画。重い計算は small_area_hazard で先に済ませる
with_hazard as (
    select p.*, h.* exclude (unit_id)
    from profile p
    left join {{ ref('small_area_hazard') }} h on h.unit_id = p.key_code
)

-- 主な指標の、全国・都道府県・市区町村 (政令指定都市は区) の中のパーセンタイル (macros/percentile.sql)。
-- 10 km 以内に駅の無い町丁目 (距離が NULL) は、どの駅よりも遠い町丁目として順位に入れる。
-- 除くと、駅の少ない地域で 10 km 近い町丁目が一番遠い側に来る
select
    *,
    {{ percentile_columns([
        'census_population',
        'census_population_density',
        'census_aged_65_over_rate',
        'facility_count',
        'nearest_station_distance_m',
        'residential_price_median_yen_per_m2',
        'commercial_price_median_yen_per_m2',
    ], rank_by={
        'nearest_station_distance_m': 'coalesce(nearest_station_distance_m, 2147483647)',
    }) }}
from with_hazard
order by key_code
