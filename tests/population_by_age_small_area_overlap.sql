-- 11 桁の内訳と 9 桁の親を同時に集計しない
with areas as (
    select key_code from {{ ref('profile_population_by_age_and_small_area') }}
)
select parent.key_code, child.key_code as child_code
from areas as child
join areas as parent on parent.key_code = left(child.key_code, 9)
where length(child.key_code) = 11
