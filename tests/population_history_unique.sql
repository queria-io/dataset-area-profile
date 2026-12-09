-- 人口の推移は地域・出典・時点で 1 行
select area_level, area_code, source, reference_date, count(*) as n
from {{ ref('profile_population_by_area') }}
group by all
having count(*) > 1
