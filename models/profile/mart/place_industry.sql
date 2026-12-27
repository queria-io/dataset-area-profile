{{ config(materialized='ephemeral') }}

{# 数える店舗・施設と、その日本標準産業分類の中分類 (2 桁) と細分類 (4 桁)。町丁目とメッシュの表が同じ数え方を
   するよう、ここにまとめる。Queria の店舗・施設のデータセット poi の places.places (台帳・公的な施設一覧・
   公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの) から、閉店 (status = closed) と位置の無い行を除く。
   ATM・駐車場などの人のいない設備は poi の別の表 (places.landmarks) にあるので入らない。
   件数は行数ではなく count_weight の合計で数える。飲食店は poi の operating_probability (今も営業している見込み。
   0〜1)、ほかの店舗・施設は 1。やめた飲食店は届け出ずに台帳に残ることがあり、行を数えると多くなる #}

select
    longitude,
    latitude,
    industry_code,
    industry_detail_code,
    coalesce(operating_probability, 1) as count_weight
from {{ ref('stg_poi_place') }}
where status <> 'closed'
  and longitude is not null
  and latitude is not null
