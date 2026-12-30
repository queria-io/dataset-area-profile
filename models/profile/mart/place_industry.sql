{{ config(materialized='ephemeral') }}

{# 数える店舗・施設と、その日本標準産業分類の中分類 (2 桁) と細分類 (4 桁)。町丁目とメッシュの表が同じ数え方を
   するよう、ここにまとめる。Queria の店舗・施設のデータセット poi の places.places (台帳・公的な施設一覧・
   公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの) から、閉店 (status = closed) と位置の無い行を除く。
   ATM・駐車場などの人のいない設備は poi の別の表 (places.landmarks) にあるので入らない。
   件数は行数ではなく poi の count_weight (0〜1) の合計で数える。飲食店のほかは 1。飲食店は、届け出ずにやめて台帳に
   残っている店を割合で除き、台帳の無い区市町村では、地図に無い店の分を地図の店に割り当てた値 #}

select
    longitude,
    latitude,
    industry_code,
    industry_detail_code,
    count_weight
from {{ ref('stg_poi_place') }}
where status <> 'closed'
  and longitude is not null
  and latitude is not null
