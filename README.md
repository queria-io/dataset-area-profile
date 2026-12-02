# 地域カルテ

町丁目と市区町村ごとのよく使う指標を 1 行に並べたデータセットです。町丁目は人口・年齢構成・店舗の種類別の数・最寄り駅・地価を、市区町村は人口・年齢構成・昼間人口・将来推計人口・人口動態・財政力指数・事業所・医療施設・店舗の数を、地域どうしを比べたり地図で塗ったりするときに 1 つの表で引けます。

元のデータセットは区分ごとの行（縦長）や地点 1 件 1 行で持っています。ここではよく使う数字だけを町丁目 1 行に写しています。細かい区分（5 歳階級など）が要るときは元のデータセットを読んでください。

## 出典と利用条件

Queria の公開データセット e_stat・ipss・nlftp・overturemaps・area_stats を読んで作ります。

| 原典 | 使うテーブル |
| --- | --- |
| [国勢調査](https://www.e-stat.go.jp/gis)（総務省統計局、令和2年・令和7年） | `e_stat.boundary.small_area`、`e_stat.census.census_small_area_age`、`e_stat.census.census_municipality_2025`、`e_stat.census.census_municipality_age_2025`、`e_stat.census.census_municipality_daytime_population` |
| [住民基本台帳人口移動報告](https://www.stat.go.jp/data/idou/)（総務省統計局） | `e_stat.migration.municipality_migration` |
| [人口動態統計](https://www.mhlw.go.jp/toukei/list/81-1.html)（厚生労働省） | `e_stat.vital_statistics.vital_events` |
| [地方財政状況調査](https://www.soumu.go.jp/iken/jokyo_chousa_shiryo.html)（総務省） | `e_stat.local_finance.fiscal_capacity` |
| [経済センサス‐活動調査](https://www.stat.go.jp/data/e-census/)（総務省・経済産業省、令和3年） | `e_stat.economic_census.establishment_industry` |
| [医療施設調査](https://www.mhlw.go.jp/toukei/list/79-1.html)（厚生労働省） | `e_stat.medical_facility.municipality_facility` |
| [日本の地域別将来推計人口（令和5年推計）](https://www.ipss.go.jp/pp-shicyoson/j/shicyoson23/t-page.asp)（国立社会保障・人口問題研究所） | `ipss.regional_projection.population` |
| [国土数値情報 駅別乗降客数データ](https://nlftp.mlit.go.jp/ksj/)（国土交通省） | `nlftp.railway.station_passenger` |
| [Overture Maps Foundation Places](https://overturemaps.org/) | `overturemaps.places.place`、`overturemaps.places.category` |
| [不動産情報ライブラリ](https://www.reinfolib.mlit.go.jp/)（国土交通省）、[アドレス・ベース・レジストリ](https://dataset.address-br.digital.go.jp/)（デジタル庁） | `area_stats.land_price.small_area` |

- 元データの利用規約に従います
- 店舗の数は Overture Places（CDLA-Permissive-2.0 ほか）から数えています
- 不動産情報ライブラリ: 「このサービスは、国土交通省の不動産情報ライブラリのAPI機能を使用していますが、提供情報の最新性、正確性、完全性等が保証されたものではありません。」

## テーブル

| テーブル | 内容 |
| --- | --- |
| `profile.small_area` | 町丁目ごとの指標。1 行が国勢調査の小地域 1 つ |
| `profile.city` | 市区町村ごとの指標。1 行が令和7年国勢調査の市区町村 1 つ（政令指定都市の区・特別区・特別区部を含む） |
| `profile.small_area_type` | 町丁目の地域類型。1 行が町丁目 1 つ |
| `profile.area_type` | 地域類型の一覧。1 行が類型 1 つ |
| `profile.area_type_model` | 地域類型のモデル。1 行がモデル 1 つで、中身の JSON はアセット |

## 使い方

つくば市の町丁目を人口の多い順に、高齢化率・飲食店の数・最寄り駅と並べる:

```sql
SELECT area_name, population, aged_65_over_rate, food_count,
       nearest_station_name, nearest_station_distance_m
FROM area_profile.profile.small_area
WHERE city_code = '08220'
ORDER BY population DESC;
```

茨城県の市町村を将来推計人口の増減率の順に、財政力指数と並べる:

```sql
SELECT city_name, population, aged_65_over_rate,
       projected_change_rate_2050, fiscal_capacity_index
FROM area_profile.profile.city
WHERE prefecture_code = '08' AND area_level <> 'ward'
ORDER BY projected_change_rate_2050;
```

## 作り方と注意

- 1 行は `e_stat.boundary.small_area` の 1 行（9 桁の町丁・字等か、11 桁の内訳）です。`key_code` で国勢調査の小地域集計と結合できます
- 年齢 4 区分は国勢調査の小地域集計の値です。秘匿の町丁目は NULL で、人数は合算先の町丁目に含まれます。高齢化率の分母は年齢不詳を除いた 3 区分の合計です
- 店舗・施設は Overture Places の位置で町丁目に入れます。閉店・重複・確からしさの低いもの（`exclude_reason` のある行）と、ATM など人のいない設備は数えません。種類は日本標準産業分類の中分類でまとめます。Overture に登録の無い店は数えられないので、実際の店舗数より少ない地域があります
- 最寄り駅は町丁目の代表点から直線距離で一番近い駅です。10 km 以内に駅が無い町丁目は NULL です。廃止された駅は含めません。乗降客数は路線ごとに値のある最新の年（直近 3 年まで）の値で、乗り換え駅は路線をまとめた値です
- 地価は `area_stats.land_price.small_area` の、住宅地・商業地それぞれ値のある最新の年（直近 3 年まで）の値です
- 時点が列ごとに違います（人口は 2020 年、店舗は取り込み時点、乗降客数と地価はそれぞれの年の列のとおり）

市区町村の表（`profile.city`）:

- 行は令和7年国勢調査の市・町村・政令指定都市の区・特別区と特別区部（13100）です。`area_level` が ward の行は親の市（`parent_city_code`）の内訳なので、市と一緒に合計すると二重に数えます。日本全域を 1 回ずつ覆うのは city と town_village の組です
- 人口・世帯・年齢 4 区分は令和7年国勢調査、昼間人口は令和2年国勢調査、事業所は令和3年経済センサス‐活動調査です。転入超過数・出生数と死亡数・財政力指数・医療施設は、それぞれ最新の年の値で、年は `*_year` の列にあります
- 政令指定都市と特別区部の行が元の表に無い値（医療施設・出生数と死亡数・将来推計人口・店舗の数）は、区の値を足しています
- 財政力指数は市区町村（特別区を含む）だけで、政令指定都市の区と特別区部は NULL です。福島県の浜通り 13 市町村は将来推計人口が個別に無いので NULL です
- 店舗の数は町丁目の表を市区町村ごとに足した値です。町丁目の表は令和2年の境界なので、令和2年より後にできた区（2024 年に再編した浜松市の 3 区）は NULL です
- 浜松市の 3 区は、令和2年以前の統計（昼間人口・将来推計人口・事業所）も NULL です。市の行には値があります

## 地域類型

町丁目を、住んでいる人と住宅の構成から類型に分けています（`profile.small_area_type`）。手順は fit と predict に分かれます。

- fit（国勢調査が新しくなったときか、作り方を変えたときに手で実行）: `uv run --group fit python scripts/fit_area_type.py census2020-v1`。結果を `reference/area_type/<名前>.json` に書き、コミットする。`dbt_project.yml` の `area_type_model` をその名前にする
- predict（毎月の Sync）: dbt の SQL（`profile_small_area_type`）が JSON を読み、類型ごとの確率を出す。scikit-learn の `predict_proba` と同じ計算で、JSON の `check` の町丁目で一致を試験する（`tests/area_type_matches_fit.sql`）

作り方:

1. 入力（`profile_area_type_features`）は、令和2年国勢調査の小地域集計の構成比（年齢 6 区分・世帯の類型・住宅の所有・住宅の建て方・就業者の産業）と、65 歳以上のいる世帯・自営業主・就業者のいない世帯の割合、人口密度、最寄り駅からの距離。構成比は clr 変換（区分の対数から平均を引く）、割合はロジット、密度と距離は対数にする。人口 50 人未満の町丁目と、秘匿・合算された町丁目は入れない。店舗の数（Overture）は地域によって登録の数が違うので入れない
2. 標準化して主成分分析を行い、固有値が 1 以上の主成分を残す
3. 主成分の上で混合ガウスモデルを当てはめる。類型の数は ICL（BIC に所属のあいまいさの罰則を足した値。Biernacki ほか 2000）が最小になる数にする。大分類の中も同じ規則で分けるかどうかを決める
4. 類型ごとに確率を出す。類型の確率は、大分類の確率 × 大分類の中の類型の確率

評価は `profile.area_type_model` にある。データを半分に分けて作ったときの大分類の一致度（調整ランド指数）と、入力に使っていない住宅地の地価の差を類型で説明できる割合（相関比）を記録する。

## ファイルの分け方

DuckLake のカタログを読まずに Parquet を直接読んでキーで 1 行を引けるよう、表は毎回まるごと作り直し、行グループを 2,048 行にしています。町丁目の表は都道府県コード（`prefecture_code`）ごとのファイルに分けています。
