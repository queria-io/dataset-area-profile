{# 全国・都道府県・市区町村の中のパーセンタイル。値がこの地域より小さい地域の割合 (%、0〜100、小数 1 桁)。
   percent_rank と同じ (同じ値の地域は同じパーセンタイル)。値が NULL の地域は数えず、自分も NULL。
   比べる地域が自分だけ (同じ区分の中で値のある地域が 1 つ) のときも NULL にする。
   区分の列 (by) が NULL の地域は、その区分のパーセンタイルを NULL にする #}
{% macro percentile(column, by=none) -%}
{%- set within -%}
partition by {{ column }} is not null{% if by %}, {{ by }}{% endif %}
{%- endset -%}
if(
    {{ column }} is not null{% if by %} and {{ by }} is not null{% endif %}
    and count(*) over ({{ within }}) >= 2,
    round(100 * percent_rank() over ({{ within }} order by {{ column }}), 1),
    null
)
{%- endmacro %}

{# 列ごとに <列>_pct_national・<列>_pct_prefecture・<列>_pct_city の 3 列を作る。
   表に prefecture_code と city_code の列があること #}
{% macro percentile_columns(columns) -%}
{%- for c in columns %}
    {{ percentile(c) }} as {{ c }}_pct_national,
    {{ percentile(c, 'prefecture_code') }} as {{ c }}_pct_prefecture,
    {{ percentile(c, 'city_code') }} as {{ c }}_pct_city{{ "," if not loop.last }}
{%- endfor %}
{%- endmacro %}
