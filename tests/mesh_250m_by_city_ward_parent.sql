-- 区のメッシュは、親の市の行にも入る
with ward as (
    select distinct area_code as city_code, parent_area as parent_code
    from {{ ref('stg_e_stat_census_municipality_daytime_population') }}
    where area_level = 'ward'
)

select m.city_code, w.parent_code, m.mesh_code
from {{ ref('profile_mesh_250m_by_city') }} m
join ward w using (city_code)
where not exists (
    select 1
    from {{ ref('profile_mesh_250m_by_city') }} p
    where p.city_code = w.parent_code and p.mesh_code = m.mesh_code
)
