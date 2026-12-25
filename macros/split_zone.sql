{# source の区域のうち 256 点を超えるものを、経度 1/columns 度・緯度 1/rows 度の升ごとの区域に分ける select。
   分けた区域は辺で接し、合わせた形と面積は元と同じ。点の少ない区域はそのまま 1 行で返す #}
{% macro split_zone(source, columns, rows) -%}
select
    layer, code, depth_min_m, depth_max_m, floor_area_ratio, building_coverage_ratio,
    unnest(if(
        st_npoints(geometry) <= 256,
        [geometry],
        list_filter(
            list_transform(
                flatten(list_transform(
                    range(floor(st_xmin(geometry) * {{ columns }})::bigint, floor(st_xmax(geometry) * {{ columns }})::bigint + 1),
                    lambda i: list_transform(
                        range(floor(st_ymin(geometry) * {{ rows }})::bigint, floor(st_ymax(geometry) * {{ rows }})::bigint + 1),
                        lambda j: [i, j]
                    )
                )),
                -- 升と辺で接するだけの所は線になるので、面だけを残す
                lambda cell: st_collectionextract(st_intersection(geometry, st_makeenvelope(
                    cell[1] / {{ columns }}.0, cell[2] / {{ rows }}.0, (cell[1] + 1) / {{ columns }}.0, (cell[2] + 1) / {{ rows }}.0
                )), 3)
            ),
            lambda part: not st_isempty(part)
        )
    )) as geometry
from {{ source }}
{%- endmacro %}
