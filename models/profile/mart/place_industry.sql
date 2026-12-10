{{ config(materialized='ephemeral') }}

{# 数える店舗・施設と、その日本標準産業分類の中分類 (2 桁) と細分類 (4 桁)。町丁目とメッシュの表が同じ数え方を
   するよう、ここにまとめる。Queria の店舗・施設のデータセット poi の places.places (台帳・公的な施設一覧・
   公式の店舗一覧・Overture Maps を突き合わせて重複を除いたもの) から、閉店 (status = closed) と位置の無い行を除く。
   ATM・駐車場などの人のいない設備は poi の別の表 (places.landmarks) にあるので入らない。
   registry_unlisted は、食品営業許可の台帳がある区市町村で台帳に載っていない、地図データだけの飲食店。
   件数の列には数えず、profile.facilities には印を付けて残す (範囲の集計で含めるかを選べるように) #}

select
    longitude,
    latitude,
    industry_code,
    industry_detail_code,
    coalesce(registry_unlisted, false) as registry_unlisted
from {{ ref('stg_poi_place') }}
where status <> 'closed'
  and longitude is not null
  and latitude is not null
