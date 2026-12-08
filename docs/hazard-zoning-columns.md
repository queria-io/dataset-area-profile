# 災害と都市計画の列（案）

町丁目の表（`profile.small_area`）と 250m メッシュの表（`profile.mesh_250m`）に、災害の想定区域と都市計画の列を足します。どちらの表にも同じ名前の列を足し、値は数字か区分のコードだけにします。

この文書は列の一覧です。列を足す PR が入ったら、この内容は各表の tabledoc.yml と README に移し、この文書は消します。

## 値の決め方

- 町丁目は町丁目の範囲（`e_stat.boundary.small_area`）、250m メッシュはメッシュの範囲で、区域と重なる部分を測ります
- 割合（`_share`）は、範囲の面積のうち区域に入る面積の割合（0〜1、小数 3 桁）です
- 最大の浸水深は、範囲にかかる区域のうち一番深い区分の下限と上限（m）です
- 区分（用途地域・区域区分）は、範囲の中で一番広い面積を占めるものです
- 距離は、町丁目は代表点、250m メッシュは中心からの直線距離（m）です。10 km 以内に無ければ NULL です

## 「判定しない」の表し方

元のデータは、提供元がオープンデータにした地域しか収録していません。収録していない地域の値は NULL にします。収録している地域で区域にかからなければ、割合と浸水深は 0、区分は「区域の外」のコードにします。

| NULL | 0・区域の外 |
| --- | --- |
| 元のデータがその地域を収録していない。区域の有無は分からない | 元のデータがその地域を収録していて、範囲は区域にかからない |

収録しているかは、元の表に行がある地域で決めます。単位は元のデータごとに違います。

| 元のデータ | 収録を決める単位 |
| --- | --- |
| 洪水（A31a）・大規模盛土（A54）・凹地（G08）・液状化・避難場所 | 全国（NULL にしない） |
| 津波（A40）・高潮（A49）・土砂災害警戒区域（A33）・急傾斜地崩壊危険区域（A47）・地すべり防止区域（A46）・災害危険区域（A48） | 都道府県 |
| 内水（A51）・用途地域・区域区分・立地適正化計画 | 市区町村 |

- 町丁目とメッシュの都道府県・市区町村は、表の `prefecture_code`・`city_code` を使います。都市計画のデータは政令指定都市を市のコードで持つので、区は親の市で判定します
- 洪水は河川ごとに作られていて、地域で収録を数えられません。想定区域の無い場所は 0 にします。想定を作っていない中小河川の周りも 0 になります
- 地すべり防止区域は所管（国土交通省・農林水産省・林野庁）ごとに公開が違います。都道府県に 1 行でもあれば収録とします。災害危険区域も、都道府県の中の一部の市区町村しか入っていないことがあります

## 列

### 浸水

| 列 | 型 | 内容 | 元 |
| --- | --- | --- | --- |
| `flood_depth_min_m` | DOUBLE | 洪水（想定最大規模）の最大の浸水深の区分の下限。「0.5m未満」のように下限の無い区分は 0 | `nlftp.hazard.flood_inundation` |
| `flood_depth_max_m` | DOUBLE | 同じ区分の上限。「20m以上」のように上限の無い区分は NULL にせず下限と同じ値 | 同上 |
| `flood_share` | DOUBLE | 洪水の想定区域にかかる割合 | 同上 |
| `pluvial_flood_depth_min_m` | DOUBLE | 内水の最大の浸水深の区分の下限 | `nlftp.hazard.pluvial_flood_inundation` |
| `pluvial_flood_depth_max_m` | DOUBLE | 同じ区分の上限 | 同上 |
| `pluvial_flood_share` | DOUBLE | 内水の想定区域にかかる割合 | 同上 |
| `storm_surge_depth_min_m` | DOUBLE | 高潮（想定最大規模）の最大の浸水深の区分の下限 | `nlftp.hazard.storm_surge_inundation` |
| `storm_surge_depth_max_m` | DOUBLE | 同じ区分の上限 | 同上 |
| `storm_surge_share` | DOUBLE | 高潮の想定区域にかかる割合 | 同上 |
| `tsunami_depth_min_m` | DOUBLE | 津波（最大クラス）の最大の浸水深の区分の下限 | `nlftp.hazard.tsunami_inundation` |
| `tsunami_depth_max_m` | DOUBLE | 同じ区分の上限 | 同上 |
| `tsunami_share` | DOUBLE | 津波の想定区域にかかる割合 | 同上 |

浸水深の区分の区切りは種類と都道府県ごとに違うので、下限と上限の 2 列で持ちます。区域の外は両方 0 です。

### 土砂災害と地盤

| 列 | 型 | 内容 | 元 |
| --- | --- | --- | --- |
| `landslide_warning_share` | DOUBLE | 土砂災害警戒区域（特別警戒区域を含む）にかかる割合。急傾斜地の崩壊・土石流・地滑りを合わせる | `nlftp.hazard.landslide_hazard_area` |
| `landslide_special_warning_share` | DOUBLE | 土砂災害特別警戒区域にかかる割合 | 同上 |
| `steep_slope_hazard_zone_share` | DOUBLE | 急傾斜地崩壊危険区域にかかる割合 | `nlftp.hazard.steep_slope_hazard_zone` |
| `landslide_prevention_zone_share` | DOUBLE | 地すべり防止区域にかかる割合 | `nlftp.hazard.landslide_prevention_zone` |
| `disaster_risk_area_share` | DOUBLE | 災害危険区域（建築基準法第39条）にかかる割合 | `nlftp.hazard.disaster_risk_area` |
| `large_fill_share` | DOUBLE | 大規模盛土造成地にかかる割合 | `nlftp.hazard.large_fill_area` |
| `low_lying_share` | DOUBLE | 凹地（周りより低い土地）にかかる割合 | `nlftp.hazard.low_lying_area` |
| `liquefaction_level` | INTEGER | 地形区分に基づく液状化の発生傾向。原典の区分のまま 1（非常に液状化しやすい）〜5（液状化しにくい）。町丁目はかかるメッシュのうち一番しやすい値。評価していない場所（海・河道など）だけの範囲は NULL | `reinfolib.disaster.mart_liquefaction_tendency` |

液状化は 250m メッシュで公開されているので、メッシュの表はコードで結んで写します。

### 都市計画

| 列 | 型 | 内容 | 元 |
| --- | --- | --- | --- |
| `use_district_code` | INTEGER | 一番広い用途地域。都市計画データ標準製品仕様書のコード（1 第一種低層住居専用地域〜13 田園住居地域）。用途地域の外は 0 | `mlit.city_planning.use_districts` |
| `floor_area_ratio` | DOUBLE | `use_district_code` の用途地域の指定容積率（%）。用途地域の外は NULL | 同上 |
| `building_coverage_ratio` | DOUBLE | 同じ用途地域の指定建ぺい率（%）。用途地域の外は NULL | 同上 |
| `use_district_share` | DOUBLE | いずれかの用途地域にかかる割合 | 同上 |
| `area_division_code` | INTEGER | 一番広い区域区分。22 市街化区域、23 市街化調整区域、21 区域区分の無い都市計画区域、26 準都市計画区域、0 都市計画区域の外 | `mlit.city_planning.areas` |
| `residential_inducement_share` | DOUBLE | 居住誘導区域にかかる割合 | `mlit.city_planning.location_optimization` |
| `urban_function_inducement_share` | DOUBLE | 都市機能誘導区域にかかる割合 | 同上 |

- 立地適正化計画は、元の表に計画の区域がある市区町村だけを収録とします。計画を作っていない市区町村と GIS データを出していない市区町村は区別できないので、どちらも NULL です
- 都市計画のデータは `mlit.city_planning`（国土交通省都市局の配布）から読みます。`reinfolib.urban_planning` は同じデータを不動産情報ライブラリ経由で取ったもので、収録している市区町村は同じです

### 避難場所

| 列 | 型 | 内容 | 元 |
| --- | --- | --- | --- |
| `nearest_evacuation_site_distance_m` | DOUBLE | 一番近い指定緊急避難場所までの直線距離（m） | `gsi.main.emergency_evacuation_site` |
| `nearest_flood_evacuation_site_distance_m` | DOUBLE | 洪水に対応する指定緊急避難場所までの直線距離 | 同上 |
| `nearest_tsunami_evacuation_site_distance_m` | DOUBLE | 津波に対応する指定緊急避難場所までの直線距離 | 同上 |

## 足さないもの

- 解説の文章や危険度の点数は持ちません。区分の意味は列の説明に書きます
- 浸水継続時間・家屋倒壊等氾濫想定区域・計画規模の洪水は、元のデータセットにまだ無いので今回は足しません
- 250m メッシュの表は人口か店舗・施設のあるメッシュだけの行です。人のいない山林のメッシュには値が付きません
