{# 町丁目・250m メッシュに、災害の想定区域と都市計画の列を付ける。範囲の表は
   unit_id・prefecture_code・city_code・batch_code・longitude・latitude・geometry・unit_area (範囲の面積) を持つ。
   1 行が unit_id 1 つの select を返す。列の決め方は README の「作り方と注意」。

   - 割合 (_share) は、範囲の面積のうち区域に入る面積の割合 (0〜1、小数 3 桁)。同じ種類の区域が重なる所は 1 回だけ数える
   - 浸水深は、範囲の 1% 以上にかかる区域のうち一番深い区分の下限と上限
   - 区分は、範囲の中で一番広い面積を占めるもの
   - 元のデータが範囲の都道府県・市区町村を収録していなければ NULL (models/profile/mart/hazard_coverage.sql) #}

{% macro hazard_zoning_columns() -%}
{% set depth_layers = ['flood', 'pluvial_flood', 'storm_surge', 'tsunami'] %}
{% set share_layers = [
    'landslide_warning', 'landslide_special_warning', 'steep_slope_hazard_zone',
    'landslide_prevention_zone', 'disaster_risk_area', 'large_fill', 'low_lying',
] %}

select
    u.unit_id,
    {%- for layer in depth_layers %}
    if(not list_contains(cv.layers, '{{ layer }}'), null, coalesce(d_{{ layer }}.depth_min_m, 0)) as {{ layer }}_depth_min_m,
    if(not list_contains(cv.layers, '{{ layer }}'), null, coalesce(d_{{ layer }}.depth_max_m, 0)) as {{ layer }}_depth_max_m,
    {{ _hazard_share(layer) }} as {{ layer }}_share,
    {%- endfor %}
    {%- for layer in share_layers %}
    {{ _hazard_share(layer) }} as {{ layer }}_share,
    {%- endfor %}
    -- 液状化は 1 (非常に液状化しやすい) 〜 5 (液状化しにくい)。範囲にかかるうち一番しやすい区分。
    -- 隣のメッシュと辺で接するだけの所を拾わないよう、範囲の 1% 以上にかかる区分だけを見る
    lq.liquefaction_level,
    if(not list_contains(cv.layers, 'use_district'), null, coalesce(ud.code, 0)) as use_district_code,
    ud.floor_area_ratio,
    ud.building_coverage_ratio,
    {{ _hazard_share('use_district') }} as use_district_share,
    if(not list_contains(cv.layers, 'area_division'), null, coalesce(ad.code, 0)) as area_division_code,
    {{ _hazard_share('residential_inducement') }} as residential_inducement_share,
    {{ _hazard_share('urban_function_inducement') }} as urban_function_inducement_share,
    cast(round(ev.distance_m) as integer) as nearest_evacuation_site_distance_m,
    cast(round(ev_flood.distance_m) as integer) as nearest_flood_evacuation_site_distance_m,
    cast(round(ev_tsunami.distance_m) as integer) as nearest_tsunami_evacuation_site_distance_m
from hz_unit u
left join hz_covered cv
    on cv.prefecture_code is not distinct from u.prefecture_code
   and cv.city_code is not distinct from u.city_code
-- share は範囲・種類ごとに 1 行。種類ごとに結合せず、範囲ごとに 1 行で持つ。
left join (
    select unit_id,
        {% for layer in depth_layers + share_layers + ['use_district', 'residential_inducement', 'urban_function_inducement'] -%}
        max(area) filter (where layer = '{{ layer }}') as {{ layer }}_area{% if not loop.last %},{% endif %}
        {% endfor -%}
    from hz_result where kind = 'share'
    group by unit_id
) s on s.unit_id = u.unit_id
{%- for layer in depth_layers %}
left join hz_depth d_{{ layer }} on d_{{ layer }}.unit_id = u.unit_id and d_{{ layer }}.layer = '{{ layer }}'
{%- endfor %}
left join hz_liquefaction lq on lq.unit_id = u.unit_id
left join hz_code ud on ud.unit_id = u.unit_id and ud.layer = 'use_district'
left join hz_code ad on ad.unit_id = u.unit_id and ad.layer = 'area_division'
left join hz_evacuation ev on ev.unit_id = u.unit_id and ev.kind = 'all'
left join hz_evacuation ev_flood on ev_flood.unit_id = u.unit_id and ev_flood.kind = 'flood'
left join hz_evacuation ev_tsunami on ev_tsunami.unit_id = u.unit_id and ev_tsunami.kind = 'tsunami'
{%- endmacro %}

{% macro _hazard_share(layer) -%}
if(not list_contains(cv.layers, '{{ layer }}'), null, round(least(coalesce(s.{{ layer }}_area, 0) / u.unit_area, 1), 3))
{%- endmacro %}

{# hazard_zoning_columns の select が読む CTE。with の中に並べる。units は範囲の表 (small_area_hazard_unit・mesh_250m_hazard_unit)、
   overlap は hazard_overlap_hooks が作った重なりの表 #}
{% macro hazard_zoning_ctes(units, overlap) -%}
{# 全国を収録とみなす layer #}
{% set national_layers = ['flood', 'large_fill', 'low_lying', 'liquefaction'] %}
hz_unit as (
    select unit_id, prefecture_code, city_code, longitude, latitude, unit_area from {{ units }}
),

-- 都市計画のデータは政令指定都市を市のコードで持つので、区は親の市のコードでも引く。
-- 区の親は、同じ都道府県の政令指定都市のコードのうち区のコード以下で一番大きいもの
-- (政令指定都市の区は市のコードの直後に番号が振られる。2024 年に再編した浜松市の旧区もこれで引ける)
hz_parent as (
    select distinct parent_area as parent_code
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level = 'ward'
),

-- 収録の有無は都道府県・市区町村の組で同じなので、メッシュごとに区域の種類の数だけ行を作らない。
-- コードが決まらない範囲も全国の種類を持つ。結合には NULL 同士も一致する条件を使う。
hz_region as (
    select distinct prefecture_code, city_code from hz_unit
),

hz_area_code as (
    select *, prefecture_code as area_code from hz_region
    union all
    select *, city_code from hz_region where city_code is not null
    union all
    select u.prefecture_code, u.city_code, max(p.parent_code)
    from hz_region u
    join hz_parent p
        on left(p.parent_code, 2) = left(u.city_code, 2)
       and p.parent_code <= u.city_code
       and substr(u.city_code, 3, 1) = '1'
    group by u.prefecture_code, u.city_code
),

hz_covered as (
    select a.prefecture_code, a.city_code,
        list_concat({{ national_layers }}, list(distinct c.layer) filter (where c.layer is not null)) as layers
    from hz_area_code a
    left join {{ ref('hazard_coverage') }} c on c.area_code = a.area_code
    group by a.prefecture_code, a.city_code
),

-- 範囲と区域の重なり。都道府県ごとに別の文で計算した表 (hazard_overlap_hooks)
hz_result as (
    select * from {{ overlap }}
),

-- 浸水深は、範囲の 1% 以上にかかる区分だけから選ぶ。データどうしの境界のずれで端がかすっただけの区域は数えない
hz_depth as (
    select r.unit_id, r.layer, max(r.depth_min_m) as depth_min_m, max_by(r.depth_max_m, [r.depth_min_m, r.depth_max_m]) as depth_max_m
    from hz_result r
    join hz_unit u using (unit_id)
    where r.kind = 'class' and r.depth_min_m is not null and r.area >= 0.01 * u.unit_area
    group by all
),

hz_liquefaction as (
    select r.unit_id, min(r.code) as liquefaction_level
    from hz_result r
    join hz_unit u using (unit_id)
    where r.kind = 'class' and r.layer = 'liquefaction' and r.area >= 0.01 * u.unit_area
    group by r.unit_id
),

-- 区分ごとの面積から一番広いものを選ぶ。区域区分は市街化区域・市街化調整区域・準都市計画区域を先に見て、
-- どれにもかからず都市計画区域にかかれば 21 (区域区分の無い都市計画区域) にする。
-- 区分は容積率・建ぺい率の違う区域を合わせた面積で選び、その区分の中で一番広い区域の容積率・建ぺい率を使う
hz_code_area as (
    select unit_id, layer, code, floor_area_ratio, building_coverage_ratio, area,
        sum(area) over (partition by unit_id, layer, code) as code_area
    from hz_result
    where kind = 'code'
),

hz_code as (
    select unit_id, layer, code, floor_area_ratio, building_coverage_ratio
    from hz_code_area
    qualify row_number() over (
        partition by unit_id, layer
        order by (layer = 'area_division' and code = 21), code_area desc, code, area desc,
            floor_area_ratio desc nulls last, building_coverage_ratio desc nulls last
    ) = 1
),

-- 指定緊急避難場所。全体・洪水に対応・津波に対応の 3 種類
hz_site as materialized (
    select 'all' as kind, longitude, latitude from {{ ref('stg_gsi_emergency_evacuation_site') }}
    union all
    select 'flood', longitude, latitude from {{ ref('stg_gsi_emergency_evacuation_site') }} where for_flood
    union all
    select 'tsunami', longitude, latitude from {{ ref('stg_gsi_emergency_evacuation_site') }} where for_tsunami
),

-- 範囲の代表点から 10 km 以内で一番近い避難場所。先に約 2 km の箱で探し、見つからない範囲だけ約 11 km の箱で探す
hz_evacuation_near as (
    select
        u.unit_id,
        s.kind,
        min(st_distance_sphere(st_point(u.latitude, u.longitude), st_point(s.latitude, s.longitude))) as distance_m
    from hz_unit u
    join hz_site s
        on s.longitude between u.longitude - 0.025 and u.longitude + 0.025
       and s.latitude between u.latitude - 0.018 and u.latitude + 0.018
    group by all
    -- 箱の角の方が近いとは限らないので、箱に内接する円 (約 2 km) の中で見つかったものだけを確定にする
    having min(st_distance_sphere(st_point(u.latitude, u.longitude), st_point(s.latitude, s.longitude))) <= 1900
),

hz_evacuation_far as (
    select
        u.unit_id,
        u.kind,
        min(st_distance_sphere(st_point(u.latitude, u.longitude), st_point(s.latitude, s.longitude))) as distance_m
    from (
        select u.*, k.kind
        from hz_unit u
        cross join (values ('all'), ('flood'), ('tsunami')) k(kind)
        anti join hz_evacuation_near n on n.unit_id = u.unit_id and n.kind = k.kind
    ) u
    join hz_site s
        on s.kind = u.kind
       and s.longitude between u.longitude - 0.15 and u.longitude + 0.15
       and s.latitude between u.latitude - 0.1 and u.latitude + 0.1
    group by all
    having min(st_distance_sphere(st_point(u.latitude, u.longitude), st_point(s.latitude, s.longitude))) <= 10000
),

hz_evacuation as (
    select * from hz_evacuation_near
    union all
    select * from hz_evacuation_far
)
{%- endmacro %}


{# 範囲と区域の重なりを、範囲の都道府県ごとに別の文で計算して overlap の表に書くフック (pre_hook に渡す)。
   1 つのクエリの中で都道府県ごとに分けても、materialized の CTE はクエリが終わるまで解放されないので、
   全国分の重なりの形を同時に持ってメモリが足りなくなる。文を分けると、一度に持つのは 1 都道府県分になる。
   範囲の表の batch_code (どの都道府県の文で計算するか) で分ける。読む区域は範囲のある所だけに
   絞るので、全国に散らばる範囲を 1 つの文に入れない。都道府県の決まらないメッシュを 1 つの文にまとめたときは、
   全国の区域の形を読んでメモリが足りなくなった。
   kind が share は区域の種類ごとの面積 (重なる区域は 1 回だけ数える)、class は浸水深と液状化の区分ごとの面積、
   code は用途地域・区域区分の区分ごとの面積。
   モデルのトランザクションの外で 1 文ずつ確定させる (トランザクションの中だと途中の結果を最後まで持つ)。
   スレッドは GitHub のランナーの 4 コアを全部使う。2 スレッドにした #43 のメモリ不足は全国分の重なりを
   1 つのクエリで持っていたときのもので、1 文が 1 都道府県分になり、区域と範囲の表もファイル (scratch) に
   置いた今は 4 スレッドにする。2 スレッドだと全国の計算が Apply の時間の上限を超えた。
   メモリの上限は 10GB。6GB では 4 スレッドの計算が上限に当たった (Apply 49024494825)。ランナーのメモリは
   16GB だが、区域の形の計算 (GEOS) の使うメモリはこの上限の外で数えるので、余りを残す。
   メモリの多い手元で作るときは、環境変数 AREA_PROFILE_HAZARD_THREADS・AREA_PROFILE_HAZARD_MEMORY_LIMIT で上書きする #}
{% macro hazard_overlap_hooks(units, overlap) -%}
{%- set hooks = [
    {'sql': "SET threads = " ~ (env_var('AREA_PROFILE_HAZARD_THREADS', '4') | int), 'transaction': false},
    {'sql': "SET memory_limit = '" ~ (env_var('AREA_PROFILE_HAZARD_MEMORY_LIMIT', '10GB') | replace("'", "")) ~ "'", 'transaction': false},
    {'sql': "SET preserve_insertion_order = false", 'transaction': false},
] -%}
{%- for i in range(1, 48) %}
    {%- set head = ('create or replace table ' ~ overlap ~ ' as ') if loop.first else ('insert into ' ~ overlap ~ ' ') %}
    {%- do hooks.append({'sql': head ~ _hazard_overlap_select(units, '%02d' % i), 'transaction': false}) %}
{%- endfor %}
{{ return(hooks) }}
{%- endmacro %}

{# 重なりの表を消し、設定を戻すフック (post_hook に渡す) #}
{% macro hazard_overlap_post_hooks(overlap) -%}
{{ return([
    {'sql': "drop table if exists " ~ overlap, 'transaction': false},
    {'sql': "RESET threads", 'transaction': false},
    {'sql': "RESET memory_limit", 'transaction': false},
    {'sql': "RESET preserve_insertion_order", 'transaction': false},
]) }}
{%- endmacro %}

{% macro _hazard_overlap_select(units, batch_code) -%}
with unit as materialized (
    select * from {{ units }}
    where batch_code = '{{ batch_code }}'
),

-- 範囲を経度・緯度 1 度の升ごとに分けて外接する四角形を作り、どれかの四角形にかかる区域だけを読む。
-- 重なる区域は必ずどれかの四角形にかかるので、結果は変わらない。1 つの四角形にすると、離島のある都道府県では
-- 間にある海の向こうの区域まで読む
box as (
    select min(st_xmin(geometry)) as xmin, max(st_xmax(geometry)) as xmax,
        min(st_ymin(geometry)) as ymin, max(st_ymax(geometry)) as ymax
    from unit
    group by floor(longitude), floor(latitude)
),

zone as (
    select z.*
    from scratch.main.hazard_zone z,
        (select list(box) as boxes, min(xmin) as xmin, max(xmax) as xmax, min(ymin) as ymin, max(ymax) as ymax from box) e
    where z.xmax >= e.xmin and z.xmin <= e.xmax and z.ymax >= e.ymin and z.ymin <= e.ymax
      and list_bool_or([
          z.xmax >= b.xmin and z.xmin <= b.xmax and z.ymax >= b.ymin and z.ymin <= b.ymax
          for b in e.boxes
      ])
),

piece as materialized (
    select *
    from (
        select
            u.unit_id,
            z.layer,
            z.code,
            z.depth_min_m,
            z.depth_max_m,
            z.floor_area_ratio,
            z.building_coverage_ratio,
            -- 座標を 1cm ほど (1e-7 度) の格子にそろえる。境界がほぼ重なる区域どうしだと、
            -- そろえずに合わせた形を作る計算が TopologyException で止まることがある
            st_reduceprecision(st_intersection(u.geometry, z.geometry), 1e-7) as geometry
        from unit u
        join zone z on st_intersects(u.geometry, z.geometry)
    )
    -- 辺で接するだけの所は除く
    where st_area(geometry) > 0
)
select
    'share' as kind, unit_id, layer, null::integer as code, null::double as depth_min_m, null::double as depth_max_m,
    null::double as floor_area_ratio, null::double as building_coverage_ratio, st_area(st_union_agg(geometry)) as area
from piece
where layer not in ('liquefaction', 'area_division')
group by unit_id, layer
union all
select 'class', unit_id, layer, code, depth_min_m, depth_max_m, null, null, sum(st_area(geometry))
from piece
where depth_min_m is not null or layer = 'liquefaction'
group by all
union all
select 'code', unit_id, layer, code, null, null, floor_area_ratio, building_coverage_ratio, st_area(st_union_agg(geometry))
from piece
where layer in ('use_district', 'area_division')
group by all
{%- endmacro %}
