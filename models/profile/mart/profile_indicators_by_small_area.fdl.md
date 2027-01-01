---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: profile.indicators_by_small_area
title:
  ja: 町丁目カルテ
  en: Town (chome) profile
description:
  ja: '町丁目ごとのよく使う指標を 1 行に並べたテーブルです。1 行が国勢調査の小地域（町丁目）1 つです。


    - census_ の列（人口・世帯・年齢）は令和2年国勢調査、registry_ の列は自治体が公開する町丁目別の住民基本台帳（今は練馬区と大津市）の registry_date
    時点、店舗は Queria の poi の取り込み時点、乗降客数は station_passenger_year の年、地価は residential_price_year・commercial_price_year
    の年の値です

    - 店舗の件数は Queria の poi に載る、閉店を除いた店舗・施設の数で、実際の店舗数より少ない地域があります

    - 細かい区分（5 歳階級など）は e_stat の国勢調査のテーブルと key_code で結合してください


    そのほかの注意は、このテーブルのガイドにあります。'
  en: 'A table that puts commonly used indicators for each town (chome) in one row.
    One row is one census small area (town).


    - Columns starting with census_ (population, households, age) are from the 2020
    Population Census. Columns starting with registry_ are from the town-level Basic
    Resident Register published by local governments (currently Nerima City and Otsu
    City) as of registry_date. Store counts are as of the Queria poi import. Station
    passenger counts are for station_passenger_year, and land prices are for residential_price_year
    and commercial_price_year

    - Store counts are the number of open stores and facilities in the Queria poi,
    so they can be lower than the actual number of stores in some areas

    - For finer breakdowns such as 5-year age groups, join the e_stat Population Census
    tables on key_code


    Other notes are in the guide for this table.'
primary_key:
- key_code
sources:
- gis
- ksj
- poi
- reinfolib
- nerima
- otsu
- toshi
- hinanbasho
columns:
- name: key_code
  title:
    ja: 小地域コード
    en: Small area code
  description:
    ja: e_stat の境界・国勢調査のテーブルと同じ
    en: Same as the e_stat boundary and Population Census tables
  entity: jp.small_area
- name: prefecture_code
  title:
    ja: 都道府県コード
    en: Prefecture code
  entity: jp.prefecture
- name: prefecture
  title:
    ja: 都道府県名
    en: Prefecture name
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 今の市区町村の 5 桁の標準地域コード。政令指定都市は区。2024 年に区を再編した浜松市では、key_code の頭 5 桁（令和2年の区）と違う
    en: 5-digit standard area code of the current municipality. Wards for designated
      cities. In Hamamatsu, which reorganized its wards in 2024, it differs from the
      first 5 digits of key_code (the 2020 ward)
  entity: jp.city
- name: city_and_county
  title:
    ja: 市区町村名
    en: Municipality name
- name: area_name
  title:
    ja: 町丁目名
    en: Town and chome name
- name: area_km2
  title:
    ja: 面積
    en: Area
  description:
    ja: km²。境界の図形から求めた値で、公式の面積とは一致しない
    en: km². Calculated from the boundary geometry; does not match the official area
- name: census_population
  title:
    ja: 人口（国勢調査）
    en: Population (Population Census)
  description:
    ja: 令和2年国勢調査
    en: 2020 (Reiwa 2) Population Census
- name: census_households
  title:
    ja: 世帯数（国勢調査）
    en: Number of households (Population Census)
  description:
    ja: 令和2年国勢調査
    en: 2020 (Reiwa 2) Population Census
- name: census_population_density
  title:
    ja: 人口密度（国勢調査）
    en: Population density (Population Census)
  description:
    ja: 人/km²
    en: persons/km²
- name: census_population_under_15
  title:
    ja: 15 歳未満人口（国勢調査）
    en: Population under 15 (Population Census)
  description:
    ja: 秘匿の町丁目は NULL（人数は合算先の町丁目に含まれる）
    en: NULL for suppressed town and block areas (their population is included in
      the aggregation target town and block area)
- name: census_population_15_64
  title:
    ja: 15〜64 歳人口（国勢調査）
    en: Population aged 15-64 (Population Census)
- name: census_population_65_over
  title:
    ja: 65 歳以上人口（国勢調査）
    en: Population aged 65 and over (Population Census)
- name: census_population_75_over
  title:
    ja: 75 歳以上人口（国勢調査）
    en: Population aged 75 and over (Population Census)
- name: census_aged_65_over_rate
  title:
    ja: 高齢化率（国勢調査）
    en: Aging rate (Population Census)
  description:
    ja: '%。65 歳以上人口 ÷ 年齢 3 区分の合計（年齢不詳を除く）'
    en: '%. Population aged 65 and over ÷ total of the 3 age groups (excluding age
      unknown)'
- name: registry_population
  title:
    ja: 人口（住民基本台帳）
    en: Population (Basic Resident Register)
  description:
    ja: 町丁目別の住民基本台帳の人口を公開している自治体の町丁目だけ。ほかは NULL（国勢調査の値で埋めていない）。registry_date 時点
    en: Only town and block areas of municipalities that publish Basic Resident Register
      population by town and block area. NULL for others (not filled with Population
      Census values). As of registry_date
- name: registry_households
  title:
    ja: 世帯数（住民基本台帳）
    en: Number of households (Basic Resident Register)
  description:
    ja: registry_population と同じ町丁目だけ
    en: Only the same town and block areas as registry_population
- name: registry_date
  title:
    ja: 住民基本台帳の時点
    en: Basic Resident Register reference date
  description:
    ja: 自治体が公開した値の調査期日（最新）
    en: Survey date of the value published by the local government (latest)
- name: facility_count
  title:
    ja: 店舗・施設の数
    en: Number of stores and facilities
  description:
    ja: Queria の poi（自治体の台帳・公的な施設一覧・公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの）のうち、閉店を除いた店舗・施設の数。飲食店は、poi
      の count_weight（やめた店と、台帳にも地図にも無い店を割合で見込んだ重み）の合計で数えるので、値は小数になる
    en: Number of shops and facilities in Queria's poi (municipal registers, public
      facility lists, official store lists and Overture Maps matched and deduplicated),
      excluding closed ones. Restaurants are counted as the sum of count_weight in
      poi, which allows for closed restaurants and for ones missing from both registers
      and the map, so the value has decimals
- name: food_count
  title:
    ja: 飲食店の数
    en: Number of restaurants
  description:
    ja: 日本標準産業分類の中分類 76 飲食店・77 持ち帰り・配達飲食サービス業。poi の count_weight の合計で、小数になる
    en: Japan Standard Industrial Classification intermediate groups 76 eating and
      drinking places and 77 food take out and delivery services. Sum of count_weight
      in poi, so it has decimals
- name: grocery_count
  title:
    ja: 食料品・日用品の店の数
    en: Number of food and daily necessities stores
  description:
    ja: 中分類 56 各種商品小売業・58 飲食料品小売業（スーパー・コンビニなど）
    en: Middle groups 56 (general merchandise retail) and 58 (food and beverage retail)
      (supermarkets, convenience stores, etc.)
- name: shopping_count
  title:
    ja: そのほかの小売店の数
    en: Number of other retail stores
  description:
    ja: 中分類 57 織物・衣服・身の回り品・59 機械器具・60 その他の小売業（ドラッグストアなど）
    en: Middle groups 57 (woven fabrics, apparel, and accessories retail), 59 (machinery
      and equipment retail), and 60 (miscellaneous retail) (drugstores, etc.)
- name: medical_count
  title:
    ja: 医療・福祉施設の数
    en: Number of medical and welfare facilities
  description:
    ja: 中分類 83 医療業・84 保健衛生・85 社会保険・社会福祉・介護事業
    en: Middle groups 83 (medical and other health services), 84 (public health and
      hygiene), and 85 (social insurance, social welfare, and care services)
- name: education_count
  title:
    ja: 教育施設の数
    en: Number of educational facilities
  description:
    ja: 中分類 81 学校教育・82 その他の教育，学習支援業
    en: Middle groups 81 (school education) and 82 (other education and learning support)
- name: nearest_station_name
  title:
    ja: 最寄り駅
    en: Nearest station
  description:
    ja: 町丁目の代表点から直線距離で一番近い駅。10 km 以内に駅が無ければ NULL
    en: Station nearest in straight-line distance from the representative point of
      the town and block area. NULL if there is no station within 10 km
- name: nearest_station_distance_m
  title:
    ja: 最寄り駅までの距離
    en: Distance to nearest station
  description:
    ja: m。直線距離
    en: m. Straight-line distance
- name: nearest_station_passenger_count
  title:
    ja: 最寄り駅の乗降客数
    en: Number of passengers at nearest station
  description:
    ja: 人/日。路線ごとに値のある最新の年（直近 3 年まで）の値で、乗り換え駅は路線をまとめた値。記載の無い駅は NULL
    en: persons/day. Value for the latest year with a value for each line (up to the
      last 3 years); for transfer stations, the lines are combined. NULL for stations
      with no entry
- name: station_passenger_year
  title:
    ja: 乗降客数の年
    en: Year of passenger boarding and alighting counts
  description:
    ja: 乗り換え駅で路線ごとに年が違うときは新しい方の年
    en: For transfer stations where the year differs by line, the newer year
- name: residential_price_year
  title:
    ja: 住宅地の地価の年
    en: Year of residential land price
  description:
    ja: 住宅地の値のある最新の年（直近 3 年まで）
    en: Latest year with a residential land value (up to the last 3 years)
- name: residential_price_median_yen_per_m2
  title:
    ja: 住宅地の地価の中央値
    en: Median residential land price
  description:
    ja: 円/㎡。area_stats.land_price.price_by_small_area_annual と同じ（町ごとの値）
    en: yen/㎡. Same as area_stats.land_price.price_by_small_area_annual (value for
      each town)
- name: commercial_price_year
  title:
    ja: 商業地の地価の年
    en: Year of commercial land price
  description:
    ja: 商業地の値のある最新の年（直近 3 年まで）
    en: Latest year with a commercial land value (up to the last 3 years)
- name: commercial_price_median_yen_per_m2
  title:
    ja: 商業地の地価の中央値
    en: Median commercial land price
  description:
    ja: 円/㎡。area_stats.land_price.price_by_small_area_annual と同じ（町ごとの値）
    en: yen/㎡. Same as area_stats.land_price.price_by_small_area_annual (value for
      each town)
- name: flood_depth_min_m
  title:
    ja: 洪水の最大の浸水深（下限）
    en: Maximum flood inundation depth (lower limit)
  description:
    ja: m。町丁目の面積の 1% 以上にかかる洪水（想定最大規模）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0
    en: m. Lower bound of the deepest inundation depth class among the assumed flood
      (maximum assumed scale) inundation zones covering 1% or more of the area of
      the town and block area. 0 for classes with no lower bound (less than 0.5m,
      etc.) and outside the zones
- name: flood_depth_max_m
  title:
    ja: 洪水の最大の浸水深（上限）
    en: Maximum flood inundation depth (upper limit)
  description:
    ja: m。flood_depth_min_m と同じ区分の上限。上限の無い区分（20m以上など）は下限と同じ値。区域の外は 0
    en: m. Upper bound of the same class as flood_depth_min_m. For classes with no
      upper bound (20m or more, etc.), same value as the lower bound. 0 outside the
      zone
- name: flood_share
  title:
    ja: 洪水の想定区域の割合
    en: Share of assumed flood inundation area
  description:
    ja: 町丁目の面積のうち洪水（想定最大規模）の想定区域に入る割合（0〜1）
    en: Share of the town and block area in the assumed flood (maximum assumed scale)
      inundation zone (0 to 1)
- name: pluvial_flood_depth_min_m
  title:
    ja: 内水の最大の浸水深（下限）
    en: Maximum inland flood depth (lower limit)
  description:
    ja: m。町丁目の面積の 1% 以上にかかる内水の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は 0。元のデータが収録していない地域は
      NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed inland
      flooding zones covering 1% or more of the area of the town and block area. 0
      for classes with no lower bound (less than 0.5m, etc.) and outside the zones.
      NULL for areas not covered by the source data
- name: pluvial_flood_depth_max_m
  title:
    ja: 内水の最大の浸水深（上限）
    en: Maximum inland flood depth (upper limit)
  description:
    ja: m。pluvial_flood_depth_min_m と同じ区分の上限。上限の無い区分（20m以上など）は下限と同じ値。区域の外は 0。元のデータが収録していない地域は
      NULL
    en: m. Upper bound of the same class as pluvial_flood_depth_min_m. For classes
      with no upper bound (20m or more, etc.), same value as the lower bound. 0 outside
      the zone. NULL for areas not covered by the source data
- name: pluvial_flood_share
  title:
    ja: 内水の想定区域の割合
    en: Share of assumed inland flooding area
  description:
    ja: 町丁目の面積のうち内水の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the town and block area in the assumed inland flooding zone (0 to
      1). NULL for areas not included in the source data
- name: storm_surge_depth_min_m
  title:
    ja: 高潮の最大の浸水深（下限）
    en: Maximum storm surge inundation depth (lower bound)
  description:
    ja: m。町丁目の面積の 1% 以上にかかる高潮（想定最大規模）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0。元のデータが収録していない地域は NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed storm
      surge (maximum assumed scale) inundation zones covering 1% or more of the area
      of the town and block area. 0 for classes with no lower bound (less than 0.5m,
      etc.) and outside the zones. NULL for areas not covered by the source data
- name: storm_surge_depth_max_m
  title:
    ja: 高潮の最大の浸水深（上限）
    en: Maximum storm surge inundation depth (upper bound)
  description:
    ja: m。storm_surge_depth_min_m と同じ区分の上限。上限の無い区分（20m以上など）は下限と同じ値。区域の外は 0。元のデータが収録していない地域は
      NULL
    en: m. Upper bound of the same class as storm_surge_depth_min_m. For classes with
      no upper bound (20m or more, etc.), same value as the lower bound. 0 outside
      the zone. NULL for areas not covered by the source data
- name: storm_surge_share
  title:
    ja: 高潮の想定区域の割合
    en: Share of area within the assumed storm surge zone
  description:
    ja: 町丁目の面積のうち高潮（想定最大規模）の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the town and block area in the assumed storm surge (maximum assumed
      scale) inundation zone (0 to 1). NULL for areas not included in the source data
- name: tsunami_depth_min_m
  title:
    ja: 津波の最大の浸水深（下限）
    en: Maximum tsunami inundation depth (lower limit)
  description:
    ja: m。町丁目の面積の 1% 以上にかかる津波（最大クラス）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0。元のデータが収録していない地域は NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed tsunami
      (maximum class) inundation zones covering 1% or more of the area of the town
      and block area. 0 for classes with no lower bound (less than 0.5m, etc.) and
      outside the zones. NULL for areas not covered by the source data
- name: tsunami_depth_max_m
  title:
    ja: 津波の最大の浸水深（上限）
    en: Maximum tsunami inundation depth (upper limit)
  description:
    ja: m。tsunami_depth_min_m と同じ区分の上限。上限の無い区分（20m以上など）は下限と同じ値。区域の外は 0。元のデータが収録していない地域は
      NULL
    en: m. Upper bound of the same class as tsunami_depth_min_m. For classes with
      no upper bound (20m or more, etc.), same value as the lower bound. 0 outside
      the zone. NULL for areas not covered by the source data
- name: tsunami_share
  title:
    ja: 津波の想定区域の割合
    en: Share of assumed tsunami inundation area
  description:
    ja: 町丁目の面積のうち津波（最大クラス）の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the town and block area in the assumed tsunami (maximum class) inundation
      zone (0 to 1). NULL for areas not included in the source data
- name: landslide_warning_share
  title:
    ja: 土砂災害警戒区域の割合
    en: Share of sediment disaster warning zones
  description:
    ja: 町丁目の面積のうち土砂災害警戒区域に入る割合（0〜1）。特別警戒区域と、指定前の基礎調査の結果を含む。急傾斜地の崩壊・土石流・地滑りを合わせる。元のデータが収録していない都道府県は
      NULL
    en: Share of the town and block area in sediment disaster warning areas (0 to
      1). Includes special warning areas and results of basic surveys before designation.
      Combines steep slope failures, debris flows and landslides. NULL for prefectures
      not included in the source data
- name: landslide_special_warning_share
  title:
    ja: 土砂災害特別警戒区域の割合
    en: Share of sediment disaster special warning zones
  description:
    ja: 町丁目の面積のうち土砂災害特別警戒区域に入る割合（0〜1）。指定前の基礎調査の結果を含む。元のデータが収録していない都道府県は NULL
    en: Share of the town and block area in sediment disaster special warning areas
      (0 to 1). Includes results of basic surveys before designation. NULL for prefectures
      not included in the source data
- name: steep_slope_hazard_zone_share
  title:
    ja: 急傾斜地崩壊危険区域の割合
    en: Share of steep slope failure hazard areas
  description:
    ja: 町丁目の面積のうち急傾斜地崩壊危険区域に入る割合（0〜1）。元のデータが収録していない都道府県は NULL
    en: Share of the town and block area in steep slope failure hazard areas (0 to
      1). NULL for prefectures not included in the source data
- name: landslide_prevention_zone_share
  title:
    ja: 地すべり防止区域の割合
    en: Share of landslide prevention zones
  description:
    ja: 町丁目の面積のうち地すべり防止区域に入る割合（0〜1）。元のデータが収録していない都道府県は NULL。所管ごとに公開が違うので、収録している都道府県でも一部の区域が無いことがある
    en: Share of the town and block area in landslide prevention areas (0 to 1). NULL
      for prefectures not included in the source data. Publication differs by the
      competent authority, so some areas may be missing even in included prefectures
- name: disaster_risk_area_share
  title:
    ja: 災害危険区域の割合
    en: Share of disaster risk zone
  description:
    ja: 町丁目の面積のうち災害危険区域に入る割合（0〜1）。建築基準法第39条の区域。元のデータが収録していない都道府県は NULL。収録している都道府県でも一部の市区町村だけのことがある
    en: Share of the town and block area in disaster hazard areas (0 to 1). Areas
      under Article 39 of the Building Standards Act. NULL for prefectures not included
      in the source data. Even in included prefectures, only some municipalities may
      be covered
- name: large_fill_share
  title:
    ja: 大規模盛土造成地の割合
    en: Share of large-scale developed embankment land
  description:
    ja: 町丁目の面積のうち大規模盛土造成地に入る割合（0〜1）。谷埋め型・腹付け型。安全性の確認が要る造成地で、直ちに危険という意味ではない
    en: Share of the town and block area on large-scale embanked developed land (0
      to 1). Valley-fill type and side-hill fill type. Developed land requiring safety
      confirmation; it does not mean immediately dangerous
- name: low_lying_share
  title:
    ja: 凹地の割合
    en: Share of depressions
  description:
    ja: 町丁目の面積のうち凹地に入る割合（0〜1）。周りより低い土地（1ha 以上）を数値標高モデルから地形だけで取り出したもので、内水氾濫の目安
    en: Share of the town and block area in depressions (0 to 1). Land lower than
      its surroundings (1ha or more) extracted from the digital elevation model using
      terrain only; an indicator of inland flooding
- name: liquefaction_level
  title:
    ja: 液状化の発生傾向
    en: Liquefaction tendency
  description:
    ja: 地形区分に基づく液状化の発生傾向。1 非常に液状化しやすい、2 液状化しやすい、3 やや液状化しやすい、4 やや液状化しにくい、5 液状化しにくい。町丁目の面積の
      1% 以上にかかる区分のうち一番しやすいもの。評価していない場所（海・河道など）だけの範囲は NULL
    en: Liquefaction tendency based on landform classification. 1 very susceptible
      to liquefaction, 2 susceptible, 3 somewhat susceptible, 4 somewhat unlikely,
      5 unlikely. The most susceptible among the classes covering 1% or more of the
      town and block area. NULL for extents consisting only of unevaluated places
      (sea, river channels, etc.)
- name: use_district_code
  title:
    ja: 用途地域
    en: Use district
  description:
    ja: 町丁目で一番広い用途地域。都市計画データ標準製品仕様書のコード（1 第一種低層住居専用地域、2 第二種低層住居専用地域、3 第一種中高層住居専用地域、4
      第二種中高層住居専用地域、5 第一種住居地域、6 第二種住居地域、7 準住居地域、8 田園住居地域、9 近隣商業地域、10 商業地域、11 準工業地域、12
      工業地域、13 工業専用地域）。用途地域の外は 0。元のデータが収録していない市区町村は NULL
    en: Largest use district in the town and block area. Code of the Standard Product
      Specification for urban planning data (1 category 1 low-rise exclusive residential
      district, 2 category 2 low-rise exclusive residential district, 3 category 1
      medium-to-high-rise exclusive residential district, 4 category 2 medium-to-high-rise
      exclusive residential district, 5 category 1 residential district, 6 category
      2 residential district, 7 quasi-residential district, 8 countryside residential
      district, 9 neighborhood commercial district, 10 commercial district, 11 quasi-industrial
      district, 12 industrial district, 13 exclusive industrial district). 0 outside
      use districts. NULL for municipalities not included in the source data
- name: floor_area_ratio
  title:
    ja: 指定容積率
    en: Designated floor area ratio
  description:
    ja: '%。use_district_code の用途地域の指定容積率。用途地域の外と元のデータに値の無い区域は NULL'
    en: '%. Designated floor area ratio of the use district in use_district_code.
      NULL outside use districts and in zones with no value in the source data'
- name: building_coverage_ratio
  title:
    ja: 指定建ぺい率
    en: Designated building coverage ratio
  description:
    ja: '%。use_district_code の用途地域の指定建ぺい率。用途地域の外と元のデータに値の無い区域は NULL'
    en: '%. Designated building coverage ratio of the use district in use_district_code.
      NULL outside use districts and in zones with no value in the source data'
- name: use_district_share
  title:
    ja: 用途地域の割合
    en: Share of use districts
  description:
    ja: 町丁目の面積のうち、いずれかの用途地域に入る割合（0〜1）。元のデータが収録していない市区町村は NULL
    en: Share of the town and block area that falls in any use district (0 to 1).
      NULL for municipalities not included in the source data
- name: area_division_code
  title:
    ja: 区域区分
    en: Area division
  description:
    ja: 町丁目で一番広い区域。22 市街化区域、23 市街化調整区域、26 準都市計画区域のうち一番広いもの。どれにもかからず都市計画区域にかかれば 21（区域区分の無い都市計画区域）、都市計画区域の外は
      0。元のデータが収録していない市区町村は NULL
    en: Largest zone in the town and block area. The largest of 22 urbanization promotion
      area, 23 urbanization control area and 26 quasi-city planning area. If none
      applies but it falls within a city planning area, 21 (city planning area without
      area division); outside city planning areas, 0. NULL for municipalities not
      included in the source data
- name: residential_inducement_share
  title:
    ja: 居住誘導区域の割合
    en: Share of residence attraction area
  description:
    ja: 町丁目の面積のうち立地適正化計画の居住誘導区域に入る割合（0〜1）。元のデータに立地適正化計画の区域が無い市区町村は NULL
    en: Share of the town and block area in the residence attraction area of the location
      normalization plan (0 to 1). NULL for municipalities whose source data has no
      location normalization plan areas
- name: urban_function_inducement_share
  title:
    ja: 都市機能誘導区域の割合
    en: Share of urban function guidance areas
  description:
    ja: 町丁目の面積のうち立地適正化計画の都市機能誘導区域に入る割合（0〜1）。元のデータに立地適正化計画の区域が無い市区町村は NULL
    en: Share of the town and block area in the urban function attraction area of
      the location normalization plan (0 to 1). NULL for municipalities whose source
      data has no location normalization plan areas
- name: nearest_evacuation_site_distance_m
  title:
    ja: 最寄りの避難場所までの距離
    en: Distance to nearest evacuation site
  description:
    ja: m。町丁目の代表点から一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the representative point of the town and block
      area to the nearest designated emergency evacuation site. NULL if there is none
      within 10 km
- name: nearest_flood_evacuation_site_distance_m
  title:
    ja: 洪水の避難場所までの距離
    en: Distance to flood evacuation site
  description:
    ja: m。町丁目の代表点から、洪水に対応する一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the representative point of the town and block
      area to the nearest designated emergency evacuation site that handles floods.
      NULL if there is none within 10 km
- name: nearest_tsunami_evacuation_site_distance_m
  title:
    ja: 津波の避難場所までの距離
    en: Distance to tsunami evacuation site
  description:
    ja: m。町丁目の代表点から、津波に対応する一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the representative point of the town and block
      area to the nearest designated emergency evacuation site that handles tsunamis.
      NULL if there is none within 10 km
- name: census_population_pct_national
  title:
    ja: 人口のパーセンタイル（全国）
    en: Population percentile (national)
  description:
    ja: '%。全国の町丁目のうち、census_population がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose census_population is
      smaller than that of this town and block area'
- name: census_population_pct_prefecture
  title:
    ja: 人口のパーセンタイル（都道府県）
    en: Population percentile (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、census_population がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose census_population
      is smaller than that of this town and block area'
- name: census_population_pct_city
  title:
    ja: 人口のパーセンタイル（市区町村）
    en: Population percentile (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、census_population がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose census_population is smaller than that of this town and block
      area'
- name: census_population_density_pct_national
  title:
    ja: 人口密度のパーセンタイル（全国）
    en: Population density percentile (national)
  description:
    ja: '%。全国の町丁目のうち、census_population_density がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose census_population_density
      is smaller than that of this town and block area'
- name: census_population_density_pct_prefecture
  title:
    ja: 人口密度のパーセンタイル（都道府県）
    en: Population density percentile (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、census_population_density がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose census_population_density
      is smaller than that of this town and block area'
- name: census_population_density_pct_city
  title:
    ja: 人口密度のパーセンタイル（市区町村）
    en: Population density percentile (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、census_population_density がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose census_population_density is smaller than that of this town and
      block area'
- name: census_aged_65_over_rate_pct_national
  title:
    ja: 高齢化率のパーセンタイル（全国）
    en: Percentile of aging rate (national)
  description:
    ja: '%。全国の町丁目のうち、census_aged_65_over_rate がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose census_aged_65_over_rate
      is smaller than that of this town and block area'
- name: census_aged_65_over_rate_pct_prefecture
  title:
    ja: 高齢化率のパーセンタイル（都道府県）
    en: Percentile of aging rate (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、census_aged_65_over_rate がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose census_aged_65_over_rate
      is smaller than that of this town and block area'
- name: census_aged_65_over_rate_pct_city
  title:
    ja: 高齢化率のパーセンタイル（市区町村）
    en: Percentile of aging rate (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、census_aged_65_over_rate がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose census_aged_65_over_rate is smaller than that of this town and
      block area'
- name: facility_count_pct_national
  title:
    ja: 店舗・施設の数のパーセンタイル（全国）
    en: Percentile of number of stores and facilities (nationwide)
  description:
    ja: '%。全国の町丁目のうち、facility_count がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose facility_count is smaller
      than that of this town and block area'
- name: facility_count_pct_prefecture
  title:
    ja: 店舗・施設の数のパーセンタイル（都道府県）
    en: Percentile of number of stores and facilities (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、facility_count がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose facility_count
      is smaller than that of this town and block area'
- name: facility_count_pct_city
  title:
    ja: 店舗・施設の数のパーセンタイル（市区町村）
    en: Percentile of number of stores and facilities (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、facility_count がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose facility_count is smaller than that of this town and block area'
- name: nearest_station_distance_m_pct_national
  title:
    ja: 最寄り駅までの距離のパーセンタイル（全国）
    en: Percentile of distance to nearest station (nationwide)
  description:
    ja: '%。全国の町丁目のうち、nearest_station_distance_m がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose nearest_station_distance_m
      is smaller than that of this town and block area'
- name: nearest_station_distance_m_pct_prefecture
  title:
    ja: 最寄り駅までの距離のパーセンタイル（都道府県）
    en: Percentile of distance to nearest station (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、nearest_station_distance_m がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose nearest_station_distance_m
      is smaller than that of this town and block area'
- name: nearest_station_distance_m_pct_city
  title:
    ja: 最寄り駅までの距離のパーセンタイル（市区町村）
    en: Percentile of distance to nearest station (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、nearest_station_distance_m がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose nearest_station_distance_m is smaller than that of this town and
      block area'
- name: residential_price_median_yen_per_m2_pct_national
  title:
    ja: 住宅地の地価のパーセンタイル（全国）
    en: Residential land price percentile (national)
  description:
    ja: '%。全国の町丁目のうち、residential_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose residential_price_median_yen_per_m2
      is smaller than that of this town and block area'
- name: residential_price_median_yen_per_m2_pct_prefecture
  title:
    ja: 住宅地の地価のパーセンタイル（都道府県）
    en: Residential land price percentile (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、residential_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose residential_price_median_yen_per_m2
      is smaller than that of this town and block area'
- name: residential_price_median_yen_per_m2_pct_city
  title:
    ja: 住宅地の地価のパーセンタイル（市区町村）
    en: Residential land price percentile (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、residential_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose residential_price_median_yen_per_m2 is smaller than that of this
      town and block area'
- name: commercial_price_median_yen_per_m2_pct_national
  title:
    ja: 商業地の地価のパーセンタイル（全国）
    en: Commercial land price percentile (national)
  description:
    ja: '%。全国の町丁目のうち、commercial_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of all town and block areas nationwide whose commercial_price_median_yen_per_m2
      is smaller than that of this town and block area'
- name: commercial_price_median_yen_per_m2_pct_prefecture
  title:
    ja: 商業地の地価のパーセンタイル（都道府県）
    en: Commercial land price percentile (prefecture)
  description:
    ja: '%。同じ都道府県の町丁目のうち、commercial_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same prefecture whose commercial_price_median_yen_per_m2
      is smaller than that of this town and block area'
- name: commercial_price_median_yen_per_m2_pct_city
  title:
    ja: 商業地の地価のパーセンタイル（市区町村）
    en: Commercial land price percentile (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）の町丁目のうち、commercial_price_median_yen_per_m2 がこの町丁目より小さい町丁目の割合'
    en: '%. Share of town and block areas in the same municipality (ward for designated
      cities) whose commercial_price_median_yen_per_m2 is smaller than that of this
      town and block area'
---
# 町丁目カルテ

町丁目ごとのよく使う指標を 1 行に並べたテーブルです。1 行が国勢調査の小地域（町丁目）1 つです。

- census_ の列（人口・世帯・年齢）は令和2年国勢調査、registry_ の列は自治体が公開する町丁目別の住民基本台帳（今は練馬区と大津市）の registry_date 時点、店舗は Queria の poi の取り込み時点、乗降客数は station_passenger_year の年、地価は residential_price_year・commercial_price_year の年の値です
- 店舗の件数は Queria の poi に載る、閉店を除いた店舗・施設の数で、実際の店舗数より少ない地域があります
- 細かい区分（5 歳階級など）は e_stat の国勢調査のテーブルと key_code で結合してください
- _pct_national・_pct_prefecture・_pct_city の列は、主な指標が全国・都道府県・市区町村（政令指定都市は区）の町丁目の中でどの位置にあるかを表すパーセンタイル（0〜100）です。自分以外の値のある町丁目のうち、値が自分より小さいものの割合で、同じ値の町丁目は同じパーセンタイルになります。値が NULL の町丁目は比較の対象に含めず、パーセンタイルも NULL です。比較する町丁目が無いときも NULL です。最寄り駅までの距離は、値が小さいほど駅に近い町丁目です。10 km 以内に駅の無い町丁目（距離が NULL）は、どの駅よりも遠い町丁目として比較の対象に含めます（その町丁目自身のパーセンタイルは NULL）
