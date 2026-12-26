{# 地域の ID の対応表。1 行が、地域 (国と、その国の地域のコード) と、その地域を指す別の ID 1 つの組。
   地域は令和7年国勢調査の都道府県と市区町村 #}

with area as (
    select
        'JP' as country,
        case when area_level = 'prefecture' then 'jp.prefecture' else 'jp.city' end as area_id_type,
        case when area_level = 'prefecture' then left(area_code, 2) else area_code end as area_id,
        -- 特別区部は全国地方公共団体コードを持たない
        case when area_code <> '13100' then {{ local_government_code('area_code') }} end as local_government_code
    from {{ ref('stg_e_stat_census_municipality_2025') }}
    where area_level in ('prefecture', 'city', 'ward', 'town_village')
),

wikidata_id as (
    select distinct id as wikidata_id, property, value from {{ ref('stg_wikidata_external_ids') }}
),

-- 都道府県は ISO 3166-2 (P300)、市区町村は団体コード (P429) で Wikidata の項目と対応させる。1 対 1 に決まる組だけを使う
area_wikidata as (
    select a.*, w.wikidata_id
    from area as a
    inner join wikidata_id as w
        on (a.area_id_type = 'jp.prefecture' and w.property = 'P300' and w.value = 'JP-' || a.area_id)
        or (a.area_id_type = 'jp.city' and w.property = 'P429' and w.value = a.local_government_code)
    qualify count(*) over (partition by a.area_id_type, a.area_id) = 1
        and count(*) over (partition by w.wikidata_id) = 1
),

identifier as (
    select country, area_id_type, area_id, 'jp.local_government_code' as id_type, local_government_code as id_value,
        'e_stat' as source
    from area
    union all
    select country, area_id_type, area_id, 'iso_3166_2', 'JP-' || area_id, 'e_stat'
    from area
    where area_id_type = 'jp.prefecture'
    union all
    select country, area_id_type, area_id, 'wikidata', wikidata_id, 'wikidata'
    from area_wikidata
    union all
    select a.country, a.area_id_type, a.area_id,
        case w.property when 'P1566' then 'geonameid' when 'P402' then 'osm_relation' end,
        w.value, 'wikidata'
    from area_wikidata as a
    inner join wikidata_id as w using (wikidata_id)
    where w.property in ('P1566', 'P402')
    union all
    -- 地方公共団体の法人番号は、検査用数字・000020・団体コードの 13 桁
    select a.country, a.area_id_type, a.area_id, 'jp.legal_entity_number', h.legal_entity_number, 'houjin_bangou'
    from area as a
    inner join {{ ref('stg_houjin_bangou') }} as h
        on substr(h.legal_entity_number, 2) = '000020' || a.local_government_code
)

select country, area_id_type, area_id, id_type, id_value, source
from identifier
where id_value is not null
order by country, area_id_type, area_id, id_type, id_value
