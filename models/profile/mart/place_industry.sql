{{ config(materialized='ephemeral') }}

{# 数える店舗・施設と、その日本標準産業分類の中分類。町丁目とメッシュの表が同じ数え方をするよう、ここにまとめる。
   数えるときに除く行 (閉店・重複・確からしさが低い) と、人のいない設備は入れない。
   詳細分類 (taxonomy_primary) の行があればその行を、無ければ既定の行を採る。詳細分類の行の
   空の値 (産業分類の無い package_locker など) を既定の行の値で埋めない #}

select
    p.longitude,
    p.latitude,
    if(t.basic_category is null, d.industry_code, t.industry_code) as industry_code
from {{ ref('stg_overturemaps_place') }} p
left join {{ ref('stg_overturemaps_category') }} t
    on t.basic_category = p.basic_category and t.taxonomy_primary = p.taxonomy_primary
left join {{ ref('stg_overturemaps_category') }} d
    on d.basic_category = p.basic_category and d.taxonomy_primary is null
where p.exclude_reason is null
  and if(t.basic_category is null, d.is_unattended, t.is_unattended) is not true
