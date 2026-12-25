-- 地域と ID の組は 1 行だけで、1 つの ID は 1 つの地域だけを指す。違う行を返す
select id_type, id_value
from {{ ref('profile_area_identifiers') }}
group by id_type, id_value
having count(*) > 1
