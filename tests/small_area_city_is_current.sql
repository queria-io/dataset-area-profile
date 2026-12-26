-- 町丁目とメッシュの市区町村コードで、市区町村の表を引ける。再編で無くなった区のコードを残さない
select distinct 'indicators_by_small_area' as source, city_code from {{ ref('profile_indicators_by_small_area') }}
where city_code not in (select city_code from {{ ref('profile_indicators_by_city') }})
union all
select distinct 'mesh_250m_by_city', city_code from {{ ref('profile_mesh_250m_by_city') }}
where city_code not in (select city_code from {{ ref('profile_indicators_by_city') }})
