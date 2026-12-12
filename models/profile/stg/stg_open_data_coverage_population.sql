{# municipal_population.main.population を読む。自治体の公開する町丁目別の人口を、自治体コード (open_data_coverage の sources の local_government_code) と一緒に読む。
   Queria の公開データセットの表をこのデータセットの raw とみなす #}

select p.*, s.local_government_code as source_lg_code
from municipal_population.main.population p
left join open_data_coverage.coverage.sources s
    on s.url = p.出典URL and s.item = 'population'
