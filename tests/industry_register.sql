-- 全国の業種別集計は、先頭の 0 を含むコードごとに 1 行とし、階層と名称を確認する。
select industry_code
from {{ ref('profile_indicators_by_industry') }}
group by industry_code
having count(*) <> 1
    or count(nullif(trim(industry_name), '')) <> 1
    or count(*) filter (
        where (industry_level = 'middle' and regexp_full_match(industry_code, '[0-9]{2}'))
           or (industry_level = 'detail' and regexp_full_match(industry_code, '[0-9]{4}'))
    ) <> 1
