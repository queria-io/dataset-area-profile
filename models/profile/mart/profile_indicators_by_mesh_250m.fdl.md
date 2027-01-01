---
$schema: https://fdl.queria.io/schemas/table/v1.json
table: profile.indicators_by_mesh_250m
title:
  ja: 250m メッシュカルテ
  en: 250 m mesh profile
description:
  ja: '250m メッシュ（4 分の 1 地域メッシュ）ごとのよく使う指標を 1 行に並べたテーブルです。1 行が、令和2年国勢調査の 250m メッシュ統計に人口か世帯のあるメッシュか、店舗・施設のあるメッシュ
    1 つです。


    - census_ の列は令和2年国勢調査の 250m メッシュ統計の公表値です。推計や按分はしていません。店舗・施設だけがあるメッシュは NULL です

    - 到達圏や描いた範囲の人口は、範囲と重なるメッシュの値に、範囲に入る割合を掛けて合計します。割合は重なる面積で求めるか、building_population_share_
    の列で求めます。境界は e_stat.boundary.mesh_250m_boundaries と mesh_code で結合します

    - 秘匿のメッシュは年齢や世帯の種類などの内訳が NULL で、その人数は近くの合算のメッシュ（is_merged）の内訳に含まれます。人口・男女別人口・世帯数・一般世帯数は秘匿のメッシュにも入っています


    そのほかの注意は、このテーブルのガイドにあります。'
  en: 'A table that puts commonly used indicators for each 250 m mesh (quarter-size
    standard grid square) in one row. One row is one mesh that has population or households
    in the 2020 Population Census 250 m mesh statistics, or that has stores or facilities.


    - Columns starting with census_ are the published values of the 2020 Population
    Census 250 m mesh statistics. They are not estimated or apportioned. They are
    NULL for meshes that have only stores and facilities

    - To get the population of an isochrone or a drawn area, multiply the values of
    each overlapping mesh by the share of the mesh inside the area and sum them. Take
    the share from the overlapping area, or from the building_population_share_ columns.
    Join the boundary e_stat.boundary.mesh_250m_boundaries on mesh_code

    - Suppressed meshes have NULL breakdowns, such as age and household type. Those
    people are included in the breakdown of the nearby merged mesh (is_merged). Population,
    population by sex, households, and general households are filled in even for suppressed
    meshes


    Other notes are in the guide for this table.'
primary_key:
- mesh_code
sources:
- e-stat
- plateau
- optimal_bvmap
- poi
- ksj
- reinfolib
- toshi
- hinanbasho
columns:
- name: mesh_code
  title:
    ja: 250m メッシュコード
    en: 250m mesh code
  description:
    ja: 4 分の 1 地域メッシュのコード（10 桁）。e_stat.census.population_by_mesh_250m・e_stat.boundary.mesh_250m_boundaries
      と同じ
    en: Code of the quarter regional mesh (10 digits). Same as e_stat.census.population_by_mesh_250m
      and e_stat.boundary.mesh_250m_boundaries
  entity: jp.mesh
- name: mesh_1km_code
  title:
    ja: 1km メッシュコード
    en: 1km mesh code
  description:
    ja: 3 次メッシュのコード（8 桁）。mesh_code の上 8 桁
    en: Code of the third-level mesh (8 digits). Upper 8 digits of mesh_code
  entity: jp.mesh
- name: mesh_500m_code
  title:
    ja: 500m メッシュコード
    en: 500m mesh code
  description:
    ja: 2 分の 1 地域メッシュのコード（9 桁）。mesh_code の上 9 桁
    en: Code of the half regional mesh (9 digits). Upper 9 digits of mesh_code
  entity: jp.mesh
- name: mesh_80km_code
  title:
    ja: 1 次メッシュコード
    en: 1st-level mesh code
  description:
    ja: mesh_code の上 4 桁。約 80 km 四方で、ファイルはこの単位で分けています
    en: First 4 digits of mesh_code. About 80 km square; files are split by this unit
  entity: jp.mesh
- name: prefecture_code
  title:
    ja: 都道府県コード
    en: Prefecture code
  description:
    ja: city_code の都道府県
    en: Prefecture of city_code
  entity: jp.prefecture
- name: city_code
  title:
    ja: 市区町村コード
    en: Municipality code
  description:
    ja: 5 桁の標準地域コード。政令指定都市は区。メッシュの中心を含む町丁目の今の市区町村で、中心がどの町丁目にも入らないときは重なる面積の一番大きい町丁目のもの。どの町丁目とも重ならないときは
      NULL
    en: 5-digit standard area code. Wards for designated cities. The current municipality
      of the town and block area containing the mesh center; for meshes whose center
      is in no town and block area, the municipality of the town and block area with
      the largest overlap. NULL for meshes overlapping no town and block area
  entity: jp.city
- name: latitude
  title:
    ja: 中心の緯度
    en: Center latitude
  description:
    ja: メッシュの中心。メッシュコードから求めた値（JGD2000）
    en: Center of the mesh. Value obtained from the mesh code (JGD2000)
- name: longitude
  title:
    ja: 中心の経度
    en: Center longitude
- name: census_population
  title:
    ja: 人口（国勢調査）
    en: Population (Population Census)
  description:
    ja: 区分コード 0010。秘匿のメッシュにも入っています
    en: Category code 0010. Also filled in for suppressed meshes
- name: census_population_male
  title:
    ja: 男の人口（国勢調査）
    en: Male population (Population Census)
  description:
    ja: 区分コード 0020。秘匿のメッシュにも入っています
    en: Category code 0020. Also filled in for suppressed meshes
- name: census_population_female
  title:
    ja: 女の人口（国勢調査）
    en: Female population (Population Census)
  description:
    ja: 区分コード 0030。秘匿のメッシュにも入っています
    en: Category code 0030. Also filled in for suppressed meshes
- name: census_population_under_15
  title:
    ja: 15 歳未満人口（国勢調査）
    en: Population under 15 (Population Census)
  description:
    ja: 区分コード 0040。秘匿のメッシュは NULL
    en: Category code 0040. NULL for suppressed meshes
- name: census_population_under_15_male
  title:
    ja: 15 歳未満の男の人口（国勢調査）
    en: Male population under 15 (Population Census)
  description:
    ja: 区分コード 0050。秘匿のメッシュは NULL
    en: Category code 0050. NULL for suppressed meshes
- name: census_population_under_15_female
  title:
    ja: 15 歳未満の女の人口（国勢調査）
    en: Female population under 15 (Population Census)
  description:
    ja: 区分コード 0060。秘匿のメッシュは NULL
    en: Category code 0060. NULL for suppressed meshes
- name: census_population_15_64
  title:
    ja: 15〜64 歳人口（国勢調査）
    en: Population aged 15-64 (Population Census)
  description:
    ja: 区分コード 0100。秘匿のメッシュは NULL
    en: Category code 0100. NULL for suppressed meshes
- name: census_population_15_64_male
  title:
    ja: 15〜64 歳の男の人口（国勢調査）
    en: Male population aged 15-64 (Population Census)
  description:
    ja: 区分コード 0110。秘匿のメッシュは NULL
    en: Category code 0110. NULL for suppressed meshes
- name: census_population_15_64_female
  title:
    ja: 15〜64 歳の女の人口（国勢調査）
    en: Female population aged 15-64 (Population Census)
  description:
    ja: 区分コード 0120。秘匿のメッシュは NULL
    en: Category code 0120. NULL for suppressed meshes
- name: census_population_65_over
  title:
    ja: 65 歳以上人口（国勢調査）
    en: Population aged 65 and over (Population Census)
  description:
    ja: 区分コード 0190。秘匿のメッシュは NULL
    en: Category code 0190. NULL for suppressed meshes
- name: census_population_65_over_male
  title:
    ja: 65 歳以上の男の人口（国勢調査）
    en: Male population aged 65 and over (Population Census)
  description:
    ja: 区分コード 0200。秘匿のメッシュは NULL
    en: Category code 0200. NULL for suppressed meshes
- name: census_population_65_over_female
  title:
    ja: 65 歳以上の女の人口（国勢調査）
    en: Female population aged 65 and over (Population Census)
  description:
    ja: 区分コード 0210。秘匿のメッシュは NULL
    en: Category code 0210. NULL for suppressed meshes
- name: census_population_75_over
  title:
    ja: 75 歳以上人口（国勢調査）
    en: Population aged 75 and over (Population Census)
  description:
    ja: 区分コード 0220。秘匿のメッシュは NULL
    en: Category code 0220. NULL for suppressed meshes
- name: census_population_75_over_male
  title:
    ja: 75 歳以上の男の人口（国勢調査）
    en: Male population aged 75 and over (Population Census)
  description:
    ja: 区分コード 0230。秘匿のメッシュは NULL
    en: Category code 0230. NULL for suppressed meshes
- name: census_population_75_over_female
  title:
    ja: 75 歳以上の女の人口（国勢調査）
    en: Female population aged 75 and over (Population Census)
  description:
    ja: 区分コード 0240。秘匿のメッシュは NULL
    en: Category code 0240. NULL for suppressed meshes
- name: census_population_85_over
  title:
    ja: 85 歳以上人口（国勢調査）
    en: Population aged 85 and over (Population Census)
  description:
    ja: 区分コード 0250。秘匿のメッシュは NULL
    en: Category code 0250. NULL for suppressed meshes
- name: census_population_85_over_male
  title:
    ja: 85 歳以上の男の人口（国勢調査）
    en: Male population aged 85 and over (Population Census)
  description:
    ja: 区分コード 0260。秘匿のメッシュは NULL
    en: Category code 0260. NULL for suppressed meshes
- name: census_population_85_over_female
  title:
    ja: 85 歳以上の女の人口（国勢調査）
    en: Female population aged 85 and over (Population Census)
  description:
    ja: 区分コード 0270。秘匿のメッシュは NULL
    en: Category code 0270. NULL for suppressed meshes
- name: census_population_95_over
  title:
    ja: 95 歳以上人口（国勢調査）
    en: Population aged 95 and over (Population Census)
  description:
    ja: 区分コード 0280。秘匿のメッシュは NULL
    en: Category code 0280. NULL for suppressed meshes
- name: census_population_95_over_male
  title:
    ja: 95 歳以上の男の人口（国勢調査）
    en: Male population aged 95 and over (Population Census)
  description:
    ja: 区分コード 0290。秘匿のメッシュは NULL
    en: Category code 0290. NULL for suppressed meshes
- name: census_population_95_over_female
  title:
    ja: 95 歳以上の女の人口（国勢調査）
    en: Female population aged 95 and over (Population Census)
  description:
    ja: 区分コード 0300。秘匿のメッシュは NULL
    en: Category code 0300. NULL for suppressed meshes
- name: census_foreign_population
  title:
    ja: 外国人人口（国勢調査）
    en: Foreign population (Population Census)
  description:
    ja: 区分コード 0310。秘匿のメッシュは NULL
    en: Category code 0310. NULL for suppressed meshes
- name: census_households
  title:
    ja: 世帯数（国勢調査）
    en: Number of households (Population Census)
  description:
    ja: 区分コード 0340。秘匿のメッシュにも入っています
    en: Category code 0340. Also filled in for suppressed meshes
- name: census_general_households
  title:
    ja: 一般世帯数（国勢調査）
    en: Number of private households (Population Census)
  description:
    ja: 区分コード 0350。秘匿のメッシュにも入っています
    en: Category code 0350. Also filled in for suppressed meshes
- name: census_households_1_person
  title:
    ja: 1 人の一般世帯数（国勢調査）
    en: Number of 1-person private households (Population Census)
  description:
    ja: 区分コード 0360。秘匿のメッシュは NULL
    en: Category code 0360. NULL for suppressed meshes
- name: census_households_2_person
  title:
    ja: 2 人の一般世帯数（国勢調査）
    en: Number of 2-person private households (Population Census)
  description:
    ja: 区分コード 0370。秘匿のメッシュは NULL
    en: Category code 0370. NULL for suppressed meshes
- name: census_households_3_person
  title:
    ja: 3 人の一般世帯数（国勢調査）
    en: Number of 3-person private households (Population Census)
  description:
    ja: 区分コード 0380。秘匿のメッシュは NULL
    en: Category code 0380. NULL for suppressed meshes
- name: census_households_4_person
  title:
    ja: 4 人の一般世帯数（国勢調査）
    en: Number of 4-person private households (Population Census)
  description:
    ja: 区分コード 0390。秘匿のメッシュは NULL
    en: Category code 0390. NULL for suppressed meshes
- name: census_households_5_person
  title:
    ja: 5 人の一般世帯数（国勢調査）
    en: Number of 5-person private households (Population Census)
  description:
    ja: 区分コード 0400。秘匿のメッシュは NULL
    en: Category code 0400. NULL for suppressed meshes
- name: census_households_6_person
  title:
    ja: 6 人の一般世帯数（国勢調査）
    en: Number of 6-person private households (Population Census)
  description:
    ja: 区分コード 0410。秘匿のメッシュは NULL
    en: Category code 0410. NULL for suppressed meshes
- name: census_households_7_over_person
  title:
    ja: 7 人以上の一般世帯数（国勢調査）
    en: Number of private households with 7 or more persons (Population Census)
  description:
    ja: 区分コード 0420。秘匿のメッシュは NULL
    en: Category code 0420. NULL for suppressed meshes
- name: census_nuclear_family_households
  title:
    ja: 核家族世帯数（国勢調査）
    en: Number of nuclear family households (Population Census)
  description:
    ja: 区分コード 0440。秘匿のメッシュは NULL
    en: Category code 0440. NULL for suppressed meshes
- name: census_households_with_under_6
  title:
    ja: 6 歳未満の世帯員のいる一般世帯数（国勢調査）
    en: Number of private households with members under 6 (Population Census)
  description:
    ja: 区分コード 0460。秘匿のメッシュは NULL
    en: Category code 0460. NULL for suppressed meshes
- name: census_households_with_65_over
  title:
    ja: 65 歳以上の世帯員のいる一般世帯数（国勢調査）
    en: Number of private households with members aged 65 and over (Population Census)
  description:
    ja: 区分コード 0470。秘匿のメッシュは NULL
    en: Category code 0470. NULL for suppressed meshes
- name: census_elderly_single_households
  title:
    ja: 高齢単身世帯数（国勢調査）
    en: Number of elderly single-person households (Population Census)
  description:
    ja: 区分コード 0490。秘匿のメッシュは NULL
    en: Category code 0490. NULL for suppressed meshes
- name: census_elderly_couple_households
  title:
    ja: 高齢夫婦世帯数（国勢調査）
    en: Number of elderly couple households (Population Census)
  description:
    ja: 区分コード 0500。秘匿のメッシュは NULL
    en: Category code 0500. NULL for suppressed meshes
- name: census_aged_65_over_rate
  title:
    ja: 高齢化率（国勢調査）
    en: Aging rate (Population Census)
  description:
    ja: '%。65 歳以上人口 ÷ 年齢 3 区分の合計（年齢不詳を除く）'
    en: '%. Population aged 65 and over ÷ total of the 3 age groups (excluding age
      unknown)'
- name: is_suppressed
  title:
    ja: 秘匿
    en: Suppressed
  description:
    ja: 内訳が秘匿され、近くのメッシュに合算されているメッシュ。店舗・施設だけがあるメッシュは NULL
    en: Mesh whose breakdown is suppressed and has been combined into a nearby mesh.
      NULL for meshes with only shops or facilities
- name: is_merged
  title:
    ja: 合算
    en: Combined total
  description:
    ja: 近くの秘匿のメッシュの内訳を含むメッシュ。店舗・施設だけがあるメッシュは NULL
    en: Mesh that includes the breakdown of nearby suppressed meshes. NULL for meshes
      that have only stores and facilities
- name: facility_count
  title:
    ja: 店舗・施設の数
    en: Number of stores and facilities
  description:
    ja: Queria の poi（自治体の台帳・公的な施設一覧・公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの）のうち、閉店を除いた店舗・施設の数。飲食店は、poi
      の count_weight（やめた店と、台帳にも地図にも無い店を割合で見込んだ重み）の合計で数えるので、値は小数になる。町丁目の表と同じ数え方
    en: Number of shops and facilities in Queria's poi (municipal registers, public
      facility lists, official store lists and Overture Maps matched and deduplicated),
      excluding closed ones. Restaurants are counted as the sum of count_weight in
      poi, which allows for closed restaurants and for ones missing from both registers
      and the map, so the value has decimals. Counted the same way as the town and
      block area table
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
- name: flood_depth_min_m
  title:
    ja: 洪水の最大の浸水深（下限）
    en: Maximum flood inundation depth (lower limit)
  description:
    ja: m。メッシュの面積の 1% 以上にかかる洪水（想定最大規模）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0
    en: m. Lower bound of the deepest inundation depth class among the assumed flood
      (maximum assumed scale) inundation zones covering 1% or more of the area of
      the mesh. 0 for classes with no lower bound (less than 0.5m, etc.) and outside
      the zones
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
    ja: メッシュの面積のうち洪水（想定最大規模）の想定区域に入る割合（0〜1）
    en: Share of the mesh area that falls within the assumed flood (maximum assumed
      scale) inundation area (0-1)
- name: pluvial_flood_depth_min_m
  title:
    ja: 内水の最大の浸水深（下限）
    en: Maximum inland flood depth (lower limit)
  description:
    ja: m。メッシュの面積の 1% 以上にかかる内水の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は 0。元のデータが収録していない地域は
      NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed inland
      flooding zones covering 1% or more of the area of the mesh. 0 for classes with
      no lower bound (less than 0.5m, etc.) and outside the zones. NULL for areas
      not covered by the source data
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
    ja: メッシュの面積のうち内水の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the mesh area that falls within the assumed inland water flooding
      area (0-1). NULL for areas not covered by the source data
- name: storm_surge_depth_min_m
  title:
    ja: 高潮の最大の浸水深（下限）
    en: Maximum storm surge inundation depth (lower bound)
  description:
    ja: m。メッシュの面積の 1% 以上にかかる高潮（想定最大規模）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0。元のデータが収録していない地域は NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed storm
      surge (maximum assumed scale) inundation zones covering 1% or more of the area
      of the mesh. 0 for classes with no lower bound (less than 0.5m, etc.) and outside
      the zones. NULL for areas not covered by the source data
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
    ja: メッシュの面積のうち高潮（想定最大規模）の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the mesh area that falls within the assumed storm surge (maximum
      assumed scale) inundation area (0-1). NULL for areas not covered by the source
      data
- name: tsunami_depth_min_m
  title:
    ja: 津波の最大の浸水深（下限）
    en: Maximum tsunami inundation depth (lower limit)
  description:
    ja: m。メッシュの面積の 1% 以上にかかる津波（最大クラス）の想定区域のうち、一番深い浸水深の区分の下限。下限の無い区分（0.5m未満など）と区域の外は
      0。元のデータが収録していない地域は NULL
    en: m. Lower bound of the deepest inundation depth class among the assumed tsunami
      (maximum class) inundation zones covering 1% or more of the area of the mesh.
      0 for classes with no lower bound (less than 0.5m, etc.) and outside the zones.
      NULL for areas not covered by the source data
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
    ja: メッシュの面積のうち津波（最大クラス）の想定区域に入る割合（0〜1）。元のデータが収録していない地域は NULL
    en: Share of the mesh area that falls within the assumed tsunami (maximum class)
      inundation area (0-1). NULL for areas not covered by the source data
- name: landslide_warning_share
  title:
    ja: 土砂災害警戒区域の割合
    en: Share of sediment disaster warning zones
  description:
    ja: メッシュの面積のうち土砂災害警戒区域に入る割合（0〜1）。特別警戒区域と、指定前の基礎調査の結果を含む。急傾斜地の崩壊・土石流・地滑りを合わせる。元のデータが収録していない都道府県は
      NULL
    en: Share of the mesh area that falls within sediment disaster warning areas (0-1).
      Includes special warning areas and results of basic surveys before designation.
      Combines steep slope failures, debris flows, and landslides. NULL for prefectures
      not covered by the source data
- name: landslide_special_warning_share
  title:
    ja: 土砂災害特別警戒区域の割合
    en: Share of sediment disaster special warning zones
  description:
    ja: メッシュの面積のうち土砂災害特別警戒区域に入る割合（0〜1）。指定前の基礎調査の結果を含む。元のデータが収録していない都道府県は NULL
    en: Share of the mesh area that falls within sediment disaster special warning
      areas (0-1). Includes results of basic surveys before designation. NULL for
      prefectures not covered by the source data
- name: steep_slope_hazard_zone_share
  title:
    ja: 急傾斜地崩壊危険区域の割合
    en: Share of steep slope failure hazard areas
  description:
    ja: メッシュの面積のうち急傾斜地崩壊危険区域に入る割合（0〜1）。元のデータが収録していない都道府県は NULL
    en: Share of the mesh area that falls within steep slope failure hazard areas
      (0-1). NULL for prefectures not covered by the source data
- name: landslide_prevention_zone_share
  title:
    ja: 地すべり防止区域の割合
    en: Share of landslide prevention zones
  description:
    ja: メッシュの面積のうち地すべり防止区域に入る割合（0〜1）。元のデータが収録していない都道府県は NULL。所管ごとに公開が違うので、収録している都道府県でも一部の区域が無いことがある
    en: Share of the mesh area that falls within landslide prevention areas (0-1).
      NULL for prefectures not covered by the source data. Publication differs by
      jurisdiction, so some areas may be missing even in covered prefectures
- name: disaster_risk_area_share
  title:
    ja: 災害危険区域の割合
    en: Share of disaster risk zone
  description:
    ja: メッシュの面積のうち災害危険区域に入る割合（0〜1）。建築基準法第39条の区域。元のデータが収録していない都道府県は NULL。収録している都道府県でも一部の市区町村だけのことがある
    en: Share of the mesh area that falls within disaster risk areas (0-1). Areas
      under Article 39 of the Building Standards Act. NULL for prefectures not covered
      by the source data. Even in covered prefectures, sometimes only some municipalities
      are included
- name: large_fill_share
  title:
    ja: 大規模盛土造成地の割合
    en: Share of large-scale developed embankment land
  description:
    ja: メッシュの面積のうち大規模盛土造成地に入る割合（0〜1）。谷埋め型・腹付け型。安全性の確認が要る造成地で、直ちに危険という意味ではない
    en: Share of the mesh area that falls within large-scale embankment developed
      land (0-1). Valley-fill type and side-hill type. Developed land that requires
      safety checks; does not mean immediate danger
- name: low_lying_share
  title:
    ja: 凹地の割合
    en: Share of depressions
  description:
    ja: メッシュの面積のうち凹地に入る割合（0〜1）。周りより低い土地（1ha 以上）を数値標高モデルから地形だけで取り出したもので、内水氾濫の目安
    en: Share of the mesh area that falls in depressions (0-1). Land lower than its
      surroundings (1ha or more) extracted from the digital elevation model using
      terrain alone; an indication of inland water flooding
- name: liquefaction_level
  title:
    ja: 液状化の発生傾向
    en: Liquefaction tendency
  description:
    ja: 地形区分に基づく液状化の発生傾向。1 非常に液状化しやすい、2 液状化しやすい、3 やや液状化しやすい、4 やや液状化しにくい、5 液状化しにくい。メッシュの面積の
      1% 以上にかかる区分のうち一番しやすいもの。評価していない場所（海・河道など）だけの範囲は NULL
    en: Liquefaction tendency based on landform classification. 1 very susceptible
      to liquefaction, 2 susceptible, 3 somewhat susceptible, 4 somewhat unlikely,
      5 unlikely. The most susceptible among the classes covering 1% or more of the
      mesh area. NULL for extents consisting only of unevaluated places (sea, river
      channels, etc.)
- name: use_district_code
  title:
    ja: 用途地域
    en: Use district
  description:
    ja: メッシュで一番広い用途地域。都市計画データ標準製品仕様書のコード（1 第一種低層住居専用地域、2 第二種低層住居専用地域、3 第一種中高層住居専用地域、4
      第二種中高層住居専用地域、5 第一種住居地域、6 第二種住居地域、7 準住居地域、8 田園住居地域、9 近隣商業地域、10 商業地域、11 準工業地域、12
      工業地域、13 工業専用地域）。用途地域の外は 0。元のデータが収録していない市区町村は NULL
    en: Largest use district in the mesh. Codes of the city planning data standard
      product specification (1 Category 1 low-rise exclusive residential district,
      2 Category 2 low-rise exclusive residential district, 3 Category 1 medium-to-high-rise
      exclusive residential district, 4 Category 2 medium-to-high-rise exclusive residential
      district, 5 Category 1 residential district, 6 Category 2 residential district,
      7 quasi-residential district, 8 rural residential district, 9 neighborhood commercial
      district, 10 commercial district, 11 quasi-industrial district, 12 industrial
      district, 13 exclusive industrial district). Outside use districts, 0. NULL
      for municipalities not covered by the source data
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
    ja: メッシュの面積のうち、いずれかの用途地域に入る割合（0〜1）。元のデータが収録していない市区町村は NULL
    en: Share of the mesh area that falls within any use district (0-1). NULL for
      municipalities not covered by the source data
- name: area_division_code
  title:
    ja: 区域区分
    en: Area division
  description:
    ja: メッシュで一番広い区域。22 市街化区域、23 市街化調整区域、26 準都市計画区域のうち一番広いもの。どれにもかからず都市計画区域にかかれば 21（区域区分の無い都市計画区域）、都市計画区域の外は
      0。元のデータが収録していない市区町村は NULL
    en: Largest area division in the mesh. The largest among 22 urbanization promotion
      area, 23 urbanization control area, and 26 quasi-city planning area. If none
      applies but it falls in a city planning area, 21 (city planning area without
      area division); outside city planning areas, 0. NULL for municipalities not
      covered by the source data
- name: residential_inducement_share
  title:
    ja: 居住誘導区域の割合
    en: Share of residence attraction area
  description:
    ja: メッシュの面積のうち立地適正化計画の居住誘導区域に入る割合（0〜1）。元のデータに立地適正化計画の区域が無い市区町村は NULL
    en: Share of the mesh area that falls within residential attraction areas of location
      optimization plans (0-1). NULL for municipalities with no location optimization
      plan area in the source data
- name: urban_function_inducement_share
  title:
    ja: 都市機能誘導区域の割合
    en: Share of urban function guidance areas
  description:
    ja: メッシュの面積のうち立地適正化計画の都市機能誘導区域に入る割合（0〜1）。元のデータに立地適正化計画の区域が無い市区町村は NULL
    en: Share of the mesh area that falls within urban function attraction areas of
      location optimization plans (0-1). NULL for municipalities with no location
      optimization plan area in the source data
- name: nearest_evacuation_site_distance_m
  title:
    ja: 最寄りの避難場所までの距離
    en: Distance to nearest evacuation site
  description:
    ja: m。メッシュの中心から一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the mesh center to the nearest designated emergency
      evacuation site. NULL if there is none within 10 km
- name: nearest_flood_evacuation_site_distance_m
  title:
    ja: 洪水の避難場所までの距離
    en: Distance to flood evacuation site
  description:
    ja: m。メッシュの中心から、洪水に対応する一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the mesh center to the nearest designated emergency
      evacuation site that handles floods. NULL if there is none within 10 km
- name: nearest_tsunami_evacuation_site_distance_m
  title:
    ja: 津波の避難場所までの距離
    en: Distance to tsunami evacuation site
  description:
    ja: m。メッシュの中心から、津波に対応する一番近い指定緊急避難場所までの直線距離。10 km 以内に無ければ NULL
    en: m. Straight-line distance from the mesh center to the nearest designated emergency
      evacuation site that handles tsunamis. NULL if there is none within 10 km
- name: building_population_share_11
  title:
    ja: 人口の割合（南西の 125m の南西のマス、建物の推計）
    en: Population share (southwest cell of the southwest 125m, estimated from buildings)
  description:
    ja: 0〜1。メッシュを縦横 4 つずつに分けた 16 マス（約 62.5m）のうち、このマスの建物の推計人口がメッシュの合計に占める割合。1 棟の人数が公開されていない建物の分は、延床面積の平方根の比で分けた値。推計人口のある建物が無いメッシュは
      NULL
    en: 0-1. Share of the mesh total held by this cell's estimated building population,
      among the 16 cells (about 62.5m) obtained by dividing the mesh into 4 by 4.
      Population of buildings whose own estimate is not published is divided in proportion
      to the square root of floor area. NULL for meshes with no building with estimated
      population
- name: building_population_share_12
  title:
    ja: 人口の割合（南西の 125m の南東のマス、建物の推計）
    en: Population share (southeast cell of the southwest 125m, estimated from buildings)
- name: building_population_share_13
  title:
    ja: 人口の割合（南西の 125m の北西のマス、建物の推計）
    en: Population share (northwest cell of the southwest 125m, estimated from buildings)
- name: building_population_share_14
  title:
    ja: 人口の割合（南西の 125m の北東のマス、建物の推計）
    en: Population share (northeast cell of the southwest 125m, estimated from buildings)
- name: building_population_share_21
  title:
    ja: 人口の割合（南東の 125m の南西のマス、建物の推計）
    en: Population share (southwest cell of the southeast 125m, estimated from buildings)
- name: building_population_share_22
  title:
    ja: 人口の割合（南東の 125m の南東のマス、建物の推計）
    en: Population share (southeast cell of the southeast 125m, estimated from buildings)
- name: building_population_share_23
  title:
    ja: 人口の割合（南東の 125m の北西のマス、建物の推計）
    en: Population share (northwest cell of the southeast 125m, estimated from buildings)
- name: building_population_share_24
  title:
    ja: 人口の割合（南東の 125m の北東のマス、建物の推計）
    en: Population share (northeast cell of the southeast 125m, estimated from buildings)
- name: building_population_share_31
  title:
    ja: 人口の割合（北西の 125m の南西のマス、建物の推計）
    en: Population share (southwest cell of the northwest 125m, estimated from buildings)
- name: building_population_share_32
  title:
    ja: 人口の割合（北西の 125m の南東のマス、建物の推計）
    en: Population share (southeast cell of the northwest 125m, estimated from buildings)
- name: building_population_share_33
  title:
    ja: 人口の割合（北西の 125m の北西のマス、建物の推計）
    en: Population share (northwest cell of the northwest 125m, estimated from buildings)
- name: building_population_share_34
  title:
    ja: 人口の割合（北西の 125m の北東のマス、建物の推計）
    en: Population share (northeast cell of the northwest 125m, estimated from buildings)
- name: building_population_share_41
  title:
    ja: 人口の割合（北東の 125m の南西のマス、建物の推計）
    en: Population share (southwest cell of the northeast 125m, estimated from buildings)
- name: building_population_share_42
  title:
    ja: 人口の割合（北東の 125m の南東のマス、建物の推計）
    en: Population share (southeast cell of the northeast 125m, estimated from buildings)
- name: building_population_share_43
  title:
    ja: 人口の割合（北東の 125m の北西のマス、建物の推計）
    en: Population share (northwest cell of the northeast 125m, estimated from buildings)
- name: building_population_share_44
  title:
    ja: 人口の割合（北東の 125m の北東のマス、建物の推計）
    en: Population share (northeast cell of the northeast 125m, estimated from buildings)
- name: census_population_pct_national
  title:
    ja: 人口のパーセンタイル（全国）
    en: Population percentile (national)
  description:
    ja: '%。全国のメッシュのうち、census_population がこのメッシュより小さいメッシュの割合'
    en: '%. Share of all meshes nationwide whose census_population is smaller than
      that of this mesh'
- name: census_population_pct_prefecture
  title:
    ja: 人口のパーセンタイル（都道府県）
    en: Population percentile (prefecture)
  description:
    ja: '%。同じ都道府県のメッシュのうち、census_population がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same prefecture whose census_population is smaller
      than that of this mesh'
- name: census_population_pct_city
  title:
    ja: 人口のパーセンタイル（市区町村）
    en: Population percentile (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）のメッシュのうち、census_population がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same municipality (ward for designated cities)
      whose census_population is smaller than that of this mesh'
- name: census_aged_65_over_rate_pct_national
  title:
    ja: 高齢化率のパーセンタイル（全国）
    en: Percentile of aging rate (national)
  description:
    ja: '%。全国のメッシュのうち、census_aged_65_over_rate がこのメッシュより小さいメッシュの割合'
    en: '%. Share of all meshes nationwide whose census_aged_65_over_rate is smaller
      than that of this mesh'
- name: census_aged_65_over_rate_pct_prefecture
  title:
    ja: 高齢化率のパーセンタイル（都道府県）
    en: Percentile of aging rate (prefecture)
  description:
    ja: '%。同じ都道府県のメッシュのうち、census_aged_65_over_rate がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same prefecture whose census_aged_65_over_rate
      is smaller than that of this mesh'
- name: census_aged_65_over_rate_pct_city
  title:
    ja: 高齢化率のパーセンタイル（市区町村）
    en: Percentile of aging rate (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）のメッシュのうち、census_aged_65_over_rate がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same municipality (ward for designated cities)
      whose census_aged_65_over_rate is smaller than that of this mesh'
- name: facility_count_pct_national
  title:
    ja: 店舗・施設の数のパーセンタイル（全国）
    en: Percentile of number of stores and facilities (nationwide)
  description:
    ja: '%。全国のメッシュのうち、facility_count がこのメッシュより小さいメッシュの割合'
    en: '%. Share of all meshes nationwide whose facility_count is smaller than that
      of this mesh'
- name: facility_count_pct_prefecture
  title:
    ja: 店舗・施設の数のパーセンタイル（都道府県）
    en: Percentile of number of stores and facilities (prefecture)
  description:
    ja: '%。同じ都道府県のメッシュのうち、facility_count がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same prefecture whose facility_count is smaller
      than that of this mesh'
- name: facility_count_pct_city
  title:
    ja: 店舗・施設の数のパーセンタイル（市区町村）
    en: Percentile of number of stores and facilities (municipality)
  description:
    ja: '%。同じ市区町村（政令指定都市は区）のメッシュのうち、facility_count がこのメッシュより小さいメッシュの割合'
    en: '%. Share of meshes in the same municipality (ward for designated cities)
      whose facility_count is smaller than that of this mesh'
---
# 250m メッシュカルテ

250m メッシュ（4 分の 1 地域メッシュ）ごとのよく使う指標を 1 行に並べたテーブルです。1 行が、令和2年国勢調査の 250m メッシュ統計に人口か世帯のあるメッシュか、店舗・施設のあるメッシュ 1 つです。

- census_ の列は令和2年国勢調査の 250m メッシュ統計の公表値です。推計や按分はしていません。店舗・施設だけがあるメッシュは NULL です
- 店舗・施設の数は Queria の poi の取り込み時点の値で、町丁目のテーブルと同じ数え方です
- 到達圏や描いた範囲の人口は、範囲と重なるメッシュの値に、範囲に入る割合を掛けて合計します。割合は重なる面積で求めるか、building_population_share_ の列で求めます。境界は e_stat.boundary.mesh_250m_boundaries と mesh_code で結合します
- building_population_share_11〜44 は、メッシュの中で人口がどこに寄っているかを表す割合です。メッシュを縦横 4 つずつに分けた 16 マスごとに、population_estimates.buildings.population_by_building の推計人口（2020 年）を足し、メッシュの合計で割りました。1 棟の人数が公開されていない建物（推計人口 10 人未満）には、メッシュの合計から人数の分かる建物を引いた残りを、延床面積の平方根の比で分けています。番号は 250m メッシュコードの続きと同じ付け方で、1 桁目が 125m、2 桁目が 62.5m の位置です（1=南西、2=南東、3=北西、4=北東）。範囲の端のメッシュは、マスごとの割合に、範囲がマスを覆う面積の割合を掛けて足すと、住宅のある位置に合わせて分けられます。建物の位置による推計で、公表値ではありません。小数第 3 位で丸めているので、合計は 1 からわずかにずれます
- 秘匿のメッシュは年齢や世帯の種類などの内訳が NULL で、その人数は近くの合算のメッシュ（is_merged）の内訳に含まれます。人口・男女別人口・世帯数・一般世帯数は秘匿のメッシュにも入っています
- 500m・1km メッシュの値は、mesh_500m_code・mesh_1km_code でまとめて合計すると求まります
- _pct_national・_pct_prefecture・_pct_city の列は、主な指標が全国・都道府県・市区町村（政令指定都市は区）のメッシュの中でどの位置にあるかを表すパーセンタイル（0〜100）です。自分以外の値のあるメッシュのうち、値が自分より小さいものの割合で、同じ値のメッシュは同じパーセンタイルになります。値が NULL のメッシュは比較の対象に含めず、パーセンタイルも NULL です。比較するメッシュが無いときも NULL です。人口と高齢化率は国勢調査のメッシュの中で、店舗・施設の数はこのテーブルのすべてのメッシュ（人口か店舗・施設のあるメッシュ）の中で比較します
