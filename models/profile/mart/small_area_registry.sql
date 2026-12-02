{{ config(materialized='ephemeral') }}

{# 町丁目ごとの住民基本台帳の人口と世帯数。自治体が町丁目別に公開している値だけを、国勢調査の小地域 (令和2年) に当てる。
   公開していない自治体の町丁目は行が無い。1 行が小地域と調査期日の 1 組。
   自治体を増やすときは、ここに union all で足す #}

with small_area as (
    select key_code, area_name
    from {{ ref('stg_e_stat_small_area') }}
    where length(key_code) in (9, 11)
),

-- 練馬区 (13120)。丁目の行は「町名 + 漢数字の丁目」で、丁目の無い町は町域計の行で小地域の名前と照合する
nerima as (
    select survey_month as reference_date, town_name, chome_number, total as population, households
    from {{ ref('stg_nerima_population_by_town') }}
    where area_level = '丁目'
    union all
    select t.survey_month, t.town_name, null, t.total, t.households
    from {{ ref('stg_nerima_population_by_town') }} t
    where t.area_level = '町域計'
      and not exists (
          select 1 from {{ ref('stg_nerima_population_by_town') }} c
          where c.area_level = '丁目' and c.town_name = t.town_name and c.survey_month = t.survey_month
      )
),

nerima_registry as (
    select s.key_code, n.reference_date, n.population, n.households
    from nerima n
    join small_area s
        on s.key_code like '13120%'
       and s.area_name = n.town_name || coalesce(['一', '二', '三', '四', '五', '六', '七', '八', '九'][n.chome_number] || '丁目', '')
),

-- 自治体の推奨データセット「地域・年齢別人口」(open_data_coverage が集めたもの)。今は大津市 (25201)。
-- 地域名を小地域の名前と照合する。同じ地域名が学区ごとに分かれた行は足し合わせ、秘匿 (X) の行がある地域は除く
odc as (
    select
        left(coalesce(nullif(全国地方公共団体コード, ''), source_lg_code), 5) as city_code,
        try_cast(調査年月日 as date) as reference_date,
        地域名 as area_name,
        try_cast(総人口 as integer) as population,
        try_cast(世帯数 as integer) as households
    from {{ ref('stg_open_data_coverage_population') }}
),

odc_registry as (
    select s.key_code, o.reference_date, sum(o.population) as population, sum(o.households) as households
    from odc o
    join small_area s
        on left(s.key_code, 5) = o.city_code
       and s.area_name = o.area_name
    where o.city_code <> '13120'
      and o.reference_date is not null
    group by all
    having count(*) = count(o.population)
)

select * from nerima_registry
union all
select * from odc_registry
