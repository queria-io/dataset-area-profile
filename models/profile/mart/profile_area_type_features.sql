{{ config(materialized=('table' if var('area_type_fit', false) else 'ephemeral'), alias='area_type_features') }}

{# 地域類型の入力。1 行が町丁目 1 つと指標 1 つ (縦長)。
   scripts/fit_area_type.py が fit に使い (--vars '{area_type_fit: true}' でテーブルにする)、
   profile_small_area_type が predict に使う。同じ SQL を通るので、fit と predict の入力は必ず一致する。

   - 構成比 (足すと 1 になる区分) は clr 変換 (区分の対数から区分の対数の平均を引く) にする。
     割合のまま主成分分析にかけると、足して 1 になる制約から見かけの相関が出るため (Aitchison の組成データ解析)。
     0 の区分は対数を取れないので、全区分に 0.005 を足して合計 1 に戻す (乗法的な置き換え)
   - 1 つの割合はロジット、密度と距離は 1 を足した対数にする
   - 国勢調査の秘匿・合算の行 (cat02 <> '1') は使わない。人口 50 人未満の町丁目と、どれかの区分の分母が 0 の町丁目は入れない
     (構成比が少数の人で大きく振れるため)。この町丁目の類型は NULL になる #}

with area as (
    select
        key_code,
        population,
        area_km2,
        nearest_station_distance_m
    from {{ ref('profile_small_area') }}
    where population >= 50 and area_km2 > 0
),

age as (
    select area as key_code, part, sum(value) as n
    from (
        select
            area,
            value,
            case
                when cat01 in ('0020', '0030', '0040') then 'age_0_14'
                when cat01 in ('0050', '0060') then 'age_15_24'
                when cat01 in ('0070', '0080', '0090', '0100') then 'age_25_44'
                when cat01 in ('0110', '0120', '0130', '0140') then 'age_45_64'
                when cat01 in ('0150', '0160') then 'age_65_74'
                when cat01 = '0200' then 'age_75_over'
            end as part
        from {{ ref('stg_e_stat_census_small_area_age') }}
        where cat02 = '1' and length(area) in (9, 11)
    )
    where part is not null
    group by all
),

household_total as (
    select area as key_code, sum(value) as n
    from {{ ref('stg_e_stat_census_small_area_household') }}
    where cat02 = '1' and length(area) in (9, 11) and cat01 = '0010'
    group by all
),

-- 世帯: 単身・夫婦と子・夫婦のみと、それ以外。分母は一般世帯数
household as (
    select area as key_code, if(cat01 = '0050', 'household_couple_child', 'household_couple_only') as part, value as n
    from {{ ref('stg_e_stat_census_small_area_household') }}
    where cat02 = '1' and length(area) in (9, 11) and cat01 in ('0040', '0050')
    union all
    select area, 'household_single', value
    from {{ ref('stg_e_stat_census_small_area_household_size') }}
    where cat02 = '1' and length(area) in (9, 11) and cat01 = '0020'
),

-- 住宅の所有: 持ち家・民営借家と、それ以外 (公営・UR・給与住宅など)。分母は住宅に住む一般世帯
tenure as (
    select area as key_code, case cat01 when '0010' then 'total' when '0020' then 'tenure_owned' else 'tenure_private_rent' end as part, value as n
    from {{ ref('stg_e_stat_census_small_area_housing') }}
    where cat02 = '1' and length(area) in (9, 11)
),

-- 住宅の建て方: 一戸建・共同住宅 (1・2 階、3〜5 階、6 階以上) と、それ以外 (長屋建・その他)。分母は主世帯数
building as (
    select area as key_code, part, sum(value) as n
    from (
        select
            area,
            value,
            case
                when cat01 = '0010' then 'total'
                when cat01 = '0020' then 'building_detached'
                when cat01 = '0050' then 'building_apartment_low'
                when cat01 = '0060' then 'building_apartment_mid'
                when cat01 in ('0070', '0080') then 'building_apartment_high'
            end as part
        from {{ ref('stg_e_stat_census_small_area_building_type') }}
        where cat02 = '1' and length(area) in (9, 11)
    )
    where part is not null
    group by all
),

-- 就業者の産業 (住んでいる人の産業): 農林漁業・建設と製造・情報と金融と専門職・小売と飲食と生活サービス・医療福祉と、それ以外
industry as (
    select area as key_code, part, sum(value) as n
    from (
        select
            area,
            value,
            case
                when cat01 = '0010' then 'total'
                when cat01 in ('0020', '0040') then 'industry_primary'
                when cat01 in ('0060', '0070') then 'industry_construction_manufacturing'
                when cat01 in ('0090', '0120', '0130', '0140') then 'industry_knowledge'
                when cat01 in ('0110', '0150', '0160') then 'industry_retail_service'
                when cat01 = '0180' then 'industry_health'
            end as part
        from {{ ref('stg_e_stat_census_small_area_industry') }}
        where cat02 = '1' and length(area) in (9, 11)
    )
    where part is not null
    group by all
),

-- 構成比の区分。分母のある区分は「それ以外」(rest) を分母から引いて作る
parts as (
    select key_code, 'age' as grp, part, n from age
    union all
    select h.key_code, 'household', h.part, h.n from household h
    union all
    select t.key_code, 'household', 'household_rest', t.n - coalesce(h.n, 0)
    from household_total t
    left join (select key_code, sum(n) as n from household group by key_code) h on h.key_code = t.key_code
    union all
    {% for name, cte in [('tenure', 'tenure'), ('building', 'building'), ('industry', 'industry')] %}
    select key_code, '{{ name }}', part, n from {{ cte }} where part <> 'total'
    union all
    select key_code, '{{ name }}', '{{ name }}_rest', sum(if(part = 'total', n, -n)) from {{ cte }}
    group by key_code having count(*) filter (where part = 'total') = 1
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

shares as (
    select
        key_code,
        grp,
        part,
        greatest(n, 0) / sum(greatest(n, 0)) over (partition by key_code, grp) as share,
        count(*) over (partition by key_code, grp) as part_count,
        sum(greatest(n, 0)) over (partition by key_code, grp) as total
    from parts
),

clr as (
    select key_code, part as feature, l - avg(l) over (partition by key_code, grp) as value, total
    from (select *, ln((share + 0.005) / (1 + 0.005 * part_count)) as l from shares where total > 0)
),

-- 1 つの割合: 65 歳以上のいる世帯 (一般世帯のうち)、自営業主 (就業者のうち)、就業者のいない世帯 (一般世帯のうち)
ratio as (
    select area as key_code, 'with_65_over' as feature,
        sum(value) filter (where cat01 = '0090') / nullif(sum(value) filter (where cat01 = '0010'), 0) as p
    from {{ ref('stg_e_stat_census_small_area_household') }}
    where cat02 = '1' and length(area) in (9, 11)
    group by all
    union all
    select area, 'self_employed',
        sum(value) filter (where cat01 = '0240') / nullif(sum(value) filter (where cat01 = '0260'), 0)
    from {{ ref('stg_e_stat_census_small_area_industry') }}
    where cat02 = '1' and length(area) in (9, 11)
    group by all
    union all
    select area, 'non_working_household',
        sum(value) filter (where cat01 = '0050') / nullif(sum(value) filter (where cat01 = '0010'), 0)
    from {{ ref('stg_e_stat_census_small_area_economic_type') }}
    where cat02 = '1' and length(area) in (9, 11)
    group by all
),

features as (
    select key_code, feature, value from clr
    union all
    select key_code, feature, ln(least(greatest(p, 0.0025), 0.9975) / (1 - least(greatest(p, 0.0025), 0.9975)))
    from ratio where p is not null
    union all
    select key_code, 'log_population_density', ln(1 + population / area_km2) from area
    union all
    -- 10 km 以内に駅の無い町丁目は 10 km とする
    select key_code, 'log_station_distance', ln(1 + coalesce(nearest_station_distance_m, 10000)) from area
),

-- どの指標も揃っている町丁目だけを入れる
complete as (
    select f.key_code
    from features f
    semi join area a on a.key_code = f.key_code
    group by f.key_code
    having count(*) = (select count(distinct feature) from features)
)

select f.key_code, f.feature, f.value
from features f
semi join complete c on c.key_code = f.key_code
order by f.key_code, f.feature
