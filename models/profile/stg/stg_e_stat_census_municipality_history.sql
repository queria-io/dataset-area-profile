{# e_stat.social_demographic_statistics.population_and_households_by_city_annual を読む。Queria の公開データセットの表をこのデータセットの raw とみなす。
   総人口 (A1101) と世帯数 (A7101) は 1980 年から 5 年ごとの国勢調査の値で、合併した市区町村は合併後の区域で足してある #}

select
    area_code,
    year,
    max(value) filter (where item_code = 'A1101') as population,
    max(value) filter (where item_code = 'A7101') as households
from e_stat.social_demographic_statistics.population_and_households_by_city_annual
where item_code in ('A1101', 'A7101')
group by area_code, year
