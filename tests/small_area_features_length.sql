-- ベクトルは 11 個の指標で、NULL や無限大を含まない
select key_code
from {{ ref('profile_small_area_features') }}
where len(features) <> 11
   or list_contains(features, null)
   or not isfinite(list_sum(features))
