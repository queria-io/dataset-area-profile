# 地域カルテ

町丁目・市区町村・250m メッシュごとのよく使う指標を 1 行に並べたデータセットです。町丁目は人口・年齢構成・店舗の種類別の数・最寄り駅・地価を、市区町村は人口・年齢構成・昼間人口・将来推計人口・人口動態・財政力指数・事業所・医療施設・店舗の数を、地域どうしを比べたり地図で塗ったりするときに 1 つの表で引けます。

元のデータセットは区分ごとの行（縦長）や地点 1 件 1 行で持っています。ここではよく使う数字だけを町丁目 1 行に写しています。男女別の 5 歳階級人口は `profile.population_by_age_and_small_area` で町丁目ごとに読めます。

## 出典と利用条件

Queria の公開データセット e_stat・ipss・nlftp・poi・area_stats・nerima・open_data_coverage・japan_address_code・mlit・reinfolib・gsi・population_estimates・wikidata・houjin_bangou を読んで作ります。

| 原典 | 使うテーブル |
| --- | --- |
| [国勢調査](https://www.e-stat.go.jp/gis)（総務省統計局、令和2年・令和7年） | `e_stat.boundary.small_area_boundaries`、`e_stat.census.population_by_age_and_small_area`、`e_stat.census.population_by_mesh_250m`、`e_stat.census.population_and_households_by_city_2025`、`e_stat.census.population_by_age_and_city_2025`、`e_stat.census.daytime_population_by_city` |
| [社会・人口統計体系](https://www.stat.go.jp/data/ssds/)（総務省統計局。1980〜2015 年の国勢調査の人口と世帯数） | `e_stat.social_demographic_statistics.population_and_households_by_city_annual` |
| [住民基本台帳人口移動報告](https://www.stat.go.jp/data/idou/)（総務省統計局） | `e_stat.migration.movers_by_city_annual` |
| [練馬区オープンデータ「世帯と人口（町丁目別）」](https://www.city.nerima.tokyo.jp/kusei/tokei/opendata/opendatasite/tokei_kusei/chouchoubetu.html)（練馬区、CC BY 4.0） | `nerima.population.by_town` |
| [大津市「地域・年齢別人口【町丁別】」](https://data.bodik.jp/dataset/252018_74445)（大津市、CC BY） | `municipal_population.main.population`、`open_data_coverage.coverage.sources` |
| [住民基本台帳に基づく人口、人口動態及び世帯数調査](https://www.soumu.go.jp/main_sosiki/jichi_gyousei/daityo/jinkou_jinkoudoutai-setaisuu.html)（総務省） | `e_stat.resident_registry.population_by_city_annual` |
| [人口動態統計](https://www.mhlw.go.jp/toukei/list/81-1.html)（厚生労働省） | `e_stat.vital_statistics.vital_events_by_city_annual` |
| [地方財政状況調査](https://www.soumu.go.jp/iken/jokyo_chousa_shiryo.html)（総務省） | `e_stat.local_finance.fiscal_capacity_by_city_annual` |
| [経済センサス‐活動調査](https://www.stat.go.jp/data/e-census/)（総務省・経済産業省、令和3年） | `e_stat.economic_census.establishments_by_industry_middle_and_city` |
| [医療施設調査](https://www.mhlw.go.jp/toukei/list/79-1.html)（厚生労働省） | `e_stat.medical_facility.medical_facilities_by_city_annual` |
| [日本の地域別将来推計人口（令和5年推計）](https://www.ipss.go.jp/pp-shicyoson/j/shicyoson23/t-page.asp)（国立社会保障・人口問題研究所） | `ipss.regional_projection.population_by_city` |
| [国土数値情報 行政区域データ](https://nlftp.mlit.go.jp/ksj/)（国土交通省） | `nlftp.boundary.municipalities` |
| [国土数値情報 駅別乗降客数データ](https://nlftp.mlit.go.jp/ksj/)（国土交通省） | `nlftp.railway.passengers_by_station_annual` |
| 店舗・施設（Queria の [poi](https://queria.io/datasets/queria/poi)。自治体の営業許可の台帳・公的な施設一覧・AllThePlaces・Overture Maps Foundation Places） | `poi.places.places` |
| [郵便番号データ](https://www.post.japanpost.jp/zipcode/download.html)（日本郵便）、[アドレス・ベース・レジストリ](https://dataset.address-br.digital.go.jp/)（デジタル庁）、国勢調査の境界データ（総務省統計局） | `japan_address_code.address.postal_code_areas`、`japan_address_code.address.postal_code_small_areas` |
| [国土数値情報](https://nlftp.mlit.go.jp/ksj/)の洪水浸水想定区域・内水浸水想定区域・高潮浸水想定区域・津波浸水想定・土砂災害警戒区域・急傾斜地崩壊危険区域・地すべり防止区域・災害危険区域・大規模盛土造成地・凹地（国土交通省） | `nlftp.hazard.flood_inundation_areas`、`nlftp.hazard.pluvial_flood_inundation_areas`、`nlftp.hazard.storm_surge_inundation_areas`、`nlftp.hazard.tsunami_inundation_areas`、`nlftp.hazard.landslide_hazard_areas`、`nlftp.hazard.steep_slope_hazard_zones`、`nlftp.hazard.landslide_prevention_zones`、`nlftp.hazard.disaster_risk_areas`、`nlftp.hazard.large_fill_areas`、`nlftp.hazard.low_lying_areas` |
| [都市計画決定GISデータ](https://www.mlit.go.jp/toshi/tosiko/toshi_tosiko_tk_000087.html)（国土交通省） | `mlit.city_planning.use_districts`、`mlit.city_planning.areas`、`mlit.city_planning.location_optimization_areas` |
| [不動産情報ライブラリ](https://www.reinfolib.mlit.go.jp/)の地形区分に基づく液状化の発生傾向図（国土交通省） | `reinfolib.disaster.liquefaction_tendency_by_mesh_250m` |
| [指定緊急避難場所データ](https://www.gsi.go.jp/bousaichiri/hinanbasho.html)（国土地理院） | `gsi.disaster.emergency_evacuation_sites` |
| [3D都市モデル（Project PLATEAU）](https://www.geospatial.jp/ckan/dataset/plateau)（国土交通省、各地方公共団体）、[国土地理院最適化ベクトルタイル](https://github.com/gsi-cyberjapan/optimal_bvmap)（国土地理院）、国勢調査から推計した建物ごとの人口 | `population_estimates.buildings.population_by_building` |
| [Wikidata](https://www.wikidata.org/)（CC0） | `wikidata.items.external_ids` |
| [国税庁法人番号公表サイト](https://www.houjin-bangou.nta.go.jp/)（国税庁） | `houjin_bangou.legal_entities.legal_entity_numbers` |
| [不動産情報ライブラリ](https://www.reinfolib.mlit.go.jp/)（国土交通省）、[アドレス・ベース・レジストリ](https://dataset.address-br.digital.go.jp/)（デジタル庁） | `area_stats.land_price.price_by_small_area_annual` |

- 元データの利用規約に従います
- 店舗の数は Queria の poi（行ごとのライセンスは poi の `registry_license_ids`・`overture_source_licenses`）から数えています
- 不動産情報ライブラリ: 「このサービスは、国土交通省の不動産情報ライブラリのAPI機能を使用していますが、提供情報の最新性、正確性、完全性等が保証されたものではありません。」

## テーブル

| テーブル | 内容 |
| --- | --- |
| `profile.indicators_by_small_area` | 町丁目ごとの指標。1 行が国勢調査の小地域 1 つ |
| `profile.indicators_by_city` | 市区町村ごとの指標。1 行が令和7年国勢調査の市区町村 1 つ（政令指定都市の区・特別区・特別区部を含む） |
| `profile.area_identifiers` | 地域を指す ID どうしの対応表（標準地域コードと、団体コード・ISO 3166-2・法人番号・Wikidata・GeoNames・OpenStreetMap）。1 行が地域と ID 1 つの組 |
| `profile.population_by_area` | 人口と世帯数の推移。1 行が地域・出典（国勢調査・住民基本台帳）・時点の 1 組 |
| `profile.indicators_by_mesh_250m` | 250m メッシュごとの人口・世帯と店舗の種類別の数。1 行が、令和2年国勢調査の 250m メッシュ統計のメッシュか、店舗・施設のあるメッシュ 1 つ |
| `profile.indicators_by_postal_code` | 郵便番号ごとの人口・世帯・年齢と店舗の種類別の数。1 行が郵便番号 1 つ。町丁目の値を郵便番号の範囲へ按分した推計値 |
| `profile.population_by_age_and_small_area` | 令和2年国勢調査の男女別 5 歳階級人口。1 行が町丁目 1 つで、代表点の 250m メッシュ順 |
| `profile.facilities` | 店舗・施設の位置を 250m メッシュの順に並べた表。1 行が店舗・施設 1 件 |
| `profile.mesh_250m_by_city` | 市区町村ごとの 250m メッシュの一覧。1 行が市区町村とメッシュの組 1 つ（メッシュの中心が入る町丁目の市区町村。政令指定都市の区と特別区は親の市・特別区部の行も持つ） |
| `profile.small_area_features` | 町丁目ごとの指標のベクトル。1 行が町丁目 1 つ（人口 50 人以上で、年齢別の人口が秘匿されておらず、10 km 以内に駅がある町丁目）。ベクトルどうしの距離が小さいほど、人口・年齢・店舗と施設・駅の指標の組が近い |
| `profile.indicators_by_industry` | 業種（日本標準産業分類の中分類と細分類）ごとの全国の店舗・施設の数と、全国の人口・世帯数の合計。1 行が中分類か細分類 1 つ |

## 使い方

つくば市の町丁目を人口の多い順に、高齢化率・飲食店の数・最寄り駅と並べる:

```sql
SELECT area_name, census_population, census_aged_65_over_rate, food_count,
       nearest_station_name, nearest_station_distance_m
FROM area_profile.profile.indicators_by_small_area
WHERE city_code = '08220'
ORDER BY census_population DESC;
```

茨城県の市町村を将来推計人口の増減率の順に、財政力指数と並べる:

```sql
SELECT city_and_county, census_population, registry_population, census_aged_65_over_rate,
       projected_change_rate_2050, fiscal_capacity_index
FROM area_profile.profile.indicators_by_city
WHERE prefecture_code = '08' AND area_level <> 'ward'
ORDER BY projected_change_rate_2050;
```

つくば市の人口の推移を、国勢調査と住民基本台帳の系列に分けて並べる:

```sql
SELECT source, reference_date, population
FROM area_profile.profile.population_by_area
WHERE area_level = 'city' AND area_code = '08220'
ORDER BY source, reference_date;
```

つくば市の町丁目の人口密度が、全国・茨城県・つくば市の町丁目の中でどの位置にあるかを並べる:

```sql
SELECT area_name, census_population_density,
       census_population_density_pct_national, census_population_density_pct_prefecture,
       census_population_density_pct_city
FROM area_profile.profile.indicators_by_small_area
WHERE city_code = '08220'
ORDER BY census_population_density DESC;
```

## 作り方と注意

災害区域の収録範囲は、都道府県と市区町村のコードの組ごとに判定します。同じ地域の町丁目やメッシュで判定を共有し、区域と重なる面積は町丁目・メッシュごとに集計します。

- 1 行は `e_stat.boundary.small_area_boundaries` の 1 行（9 桁の町丁・字等か、11 桁の内訳）です。`key_code` で国勢調査の小地域集計と結合できます
- `profile.population_by_age_and_small_area` で範囲の人口を求めるときは、代表点（`longitude`・`latitude`）が範囲に入る町丁目の人数を男女別・階級別に合計します。0〜74 歳は 5 歳階級、75 歳以上は 1 区分です。男女別の 5 歳階級の合計に年齢不詳（`age_unknown`）を足すと総数になります。秘匿の町丁目は各階級と年齢不詳が NULL で、人数は合算先の町丁目に含まれます
- 年齢 4 区分は国勢調査の小地域集計の値です。秘匿の町丁目は NULL で、人数は合算先の町丁目に含まれます。高齢化率の分母は年齢不詳を除いた 3 区分の合計です
- 店舗・施設は Queria の poi の `places.places`（自治体の台帳・公的な施設一覧・公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの）の位置で町丁目と 250m メッシュに入れます。閉店（`status` が closed）と位置の無い行は数えません。ATM・駐車場などの人のいない設備は poi の別の表にあるので入りません。種類は日本標準産業分類の中分類でまとめ、`profile.facilities` には細分類（4 桁）も持ちます。poi に載っていない店は数えられないので、実際の店舗数より少ない地域があります
- 最寄り駅は町丁目の代表点から直線距離で一番近い駅です。10 km 以内に駅が無い町丁目は NULL です。廃止された駅は含めません。乗降客数は路線ごとに値のある最新の年（直近 3 年まで）の値で、乗り換え駅は路線をまとめた値です
- 地価は `area_stats.land_price.price_by_small_area_annual` の、住宅地・商業地それぞれ値のある最新の年（直近 3 年まで）の値です
- `_pct_national`・`_pct_prefecture`・`_pct_city` の列は、主な指標（町丁目は人口・人口密度・高齢化率・店舗・施設の数・最寄り駅までの距離・住宅地と商業地の地価、250m メッシュは人口・高齢化率・店舗・施設の数）が、全国・同じ都道府県・同じ市区町村（政令指定都市は区）の中でどの位置にあるかを表すパーセンタイル（0〜100）です。自分以外の値のある地域のうち、値が自分より小さいものの割合です。値が NULL の地域は比較の対象に含めません。ただし最寄り駅までの距離は、10 km 以内に駅の無い町丁目もどの駅よりも遠い町丁目として比較の対象に含めます
- 250m メッシュの市区町村は、メッシュの中心を含む町丁目の市区町村です。中心がどの町丁目にも入らないメッシュは、重なる面積の一番大きい町丁目の市区町村にします
- 時点が列ごとに違います（人口は 2020 年、店舗は取り込み時点、乗降客数と地価はそれぞれの年の列のとおり）
- `profile.indicators_by_mesh_250m` の人口と世帯は国勢調査の 250m メッシュ統計の公表値です。範囲の人口は、範囲と重なるメッシュの値に、範囲に入る割合を掛けて合計します。範囲の端のメッシュは、`building_population_share_11`〜`44`（メッシュの 16 マスごとの、建物の推計人口の割合）を使うと、面積でなく住宅のある位置で分けられます。秘匿のメッシュは年齢や世帯の種類などの内訳が NULL で、人数は近くの合算のメッシュ（`is_merged`）の内訳に含まれます。店舗・施設だけがあるメッシュは `census_` の列と `is_suppressed`・`is_merged` が NULL です
- `profile.indicators_by_industry` は、地域の 1 店あたりの人口を全国と比べるときの基準です。店舗・施設の数は `profile.facilities`、人口と世帯数は `profile.indicators_by_mesh_250m` と同じ数え方です。両表の産業分類コードは日本標準産業分類（平成25年改定）の中分類（2 桁）・細分類（4 桁）です。中分類の名称は `reference/industry.csv`（日本標準産業分類）、細分類の名称は poi の `industry_detail_name` から付けます。[Ossie モデル](semantics/industry.ossie.yaml) は、`profile.facilities` の `industry_code` と `industry_detail_code`、`profile.indicators_by_industry` の `industry_code` から、依存先の `e_stat.code.industry2013.id` を参照します。表示名は同じ版の台帳の `title` から取得します。未分類の NULL は照合しません。先頭の 0 を残し、同じ改定・同じ桁数のコードで照合してください
- 範囲の店舗・施設は、範囲に丸ごと入るメッシュは `profile.indicators_by_mesh_250m` の件数を使い、範囲の端のメッシュだけ `profile.facilities` の点のうち範囲に入るものの `count_weight` を合計します
- 町丁目と 250m メッシュの災害と都市計画の列は、町丁目の境界・メッシュの四角形と区域の重なりから求めます。割合（`_share`）は面積のうち区域に入る割合（0〜1）、浸水深は範囲の面積の 1% 以上にかかる一番深い区分の下限と上限（端がかすっただけの区域は数えません）、用途地域と区域区分は一番広いもの、避難場所までの距離は町丁目の代表点・メッシュの中心からの直線距離です
- 元のデータは提供元がオープンデータにした地域だけを収録しています。収録していない地域の列は NULL（判定しない）で、収録していて区域にかからなければ 0 か区域の外のコード（0）です。収録しているかは、内水・用途地域・区域区分・立地適正化計画は市区町村、高潮・津波・土砂災害の各区域・災害危険区域は都道府県の単位で決めます。洪水・大規模盛土・凹地・液状化・避難場所は全国を収録とみなします。洪水・大規模盛土・凹地の割合は NULL になりません（想定を作っていない中小河川の周りも洪水は 0 です）。液状化は評価していない場所（海・河道など）だけの範囲、避難場所までの距離は 10 km 以内に避難場所が無い範囲で NULL です
- 区域の範囲は概ねの位置で、不動産の重要事項説明や建築確認申請の根拠には使えません

市区町村の表（`profile.indicators_by_city`）:

- 行は令和7年国勢調査の市・町村・政令指定都市の区・特別区と特別区部（13100）です。`area_level` が ward の行は親の市（`parent_city_code`）の内訳なので、市と一緒に合計すると二重に数えます。日本全域を 1 回ずつ覆うのは city と town_village の組です
- 人口・世帯・年齢 4 区分は令和7年国勢調査、昼間人口は令和2年国勢調査、事業所は令和3年経済センサス‐活動調査です。転入超過数・出生数と死亡数・財政力指数・医療施設は、それぞれ最新の年の値で、年は `*_year` の列にあります
- 政令指定都市と特別区部の行が元の表に無い値（医療施設・出生数と死亡数・将来推計人口・店舗の数）は、区の値を足しています
- 財政力指数は市区町村（特別区を含む）だけで、政令指定都市の区と特別区部は NULL です。福島県の浜通り 13 市町村は将来推計人口が個別に無いので NULL です
- 店舗の数は町丁目の表を市区町村ごとに足した値です
- 町丁目と 250m メッシュの表の `city_code` は今の市区町村です。町丁目は令和2年の境界なので、2024 年に区を再編した浜松市では、町丁目の `key_code` の頭 5 桁（令和2年の区）と違います
- 浜松市の 3 区は、令和7年国勢調査より前の統計（昼間人口・将来推計人口・事業所）が NULL です。市の行には値があります
- 人口と世帯の列は出典を名前の先頭に付けています。`census_` は国勢調査、`registry_` は住民基本台帳です。国勢調査は 5 年ごとに住んでいる人を数え、住民基本台帳は住民票の登録を数える（市区町村は毎年 1 月 1 日時点、町丁目は自治体が公開した各月の 1 日時点）ので、同じ地域でも値が違います
- 町丁目の `registry_` の列は、町丁目別の住民基本台帳の人口を公開している自治体（今は練馬区）の町丁目だけに値があります。ほかの町丁目は NULL で、国勢調査の値では埋めていません

## ファイルの分け方

DuckLake のカタログを読まずに Parquet を直接読んでキーで 1 行を引けるよう、表は毎回まるごと作り直し、行グループを 2,048 行にしています。町丁目カルテ（`profile.indicators_by_small_area`）は都道府県コード（`prefecture_code`）ごとのファイルに、男女別 5 歳階級人口・店舗・施設・250m メッシュの表は 1 次メッシュコード（`mesh_80km_code`）ごとのファイルに分けています。

## ライセンス

このリポジトリのコードのライセンスは [FSL-1.1-MIT](LICENSE.md) です。自分や自社のために使う・動かす・直すのは自由で、同じものを他社向けのサービスとして提供することを禁じます。各バージョンは公開から 2 年たつと MIT License になります。データには適用されません。データの利用条件は、出典の説明を確認してください。
