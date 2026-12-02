{# 全国・都道府県・市区町村の中のパーセンタイル。値がこの地域より小さい地域の割合 (%、0〜100、小数 1 桁)。
   percent_rank と同じ (同じ値の地域は同じパーセンタイル)。値が NULL の地域は数えず、自分も NULL。
   比較する地域が自分だけ (同じ区分の中で値のある地域が 1 つ) のときも NULL にする。
   区分の列 (by) が NULL の地域は、その区分のパーセンタイルを NULL にする。
   rank_by を渡すと、比較の対象と順位をその式で決める (NULL に意味のある列で、NULL の地域も順位に入れるため)。
   そのときも、column が NULL の地域自身のパーセンタイルは NULL #}
{% macro percentile(column, by=none, rank_by=none) -%}
{%- set key = rank_by or column -%}
{%- set within -%}
partition by {{ key }} is not null{% if by %}, {{ by }}{% endif %}
{%- endset -%}
if(
    {{ column }} is not null and {{ key }} is not null{% if by %} and {{ by }} is not null{% endif %}
    and count(*) over ({{ within }}) >= 2,
    round(100 * percent_rank() over ({{ within }} order by {{ key }}), 1),
    null
)
{%- endmacro %}

{# 列ごとに <列>_pct_national・<列>_pct_prefecture・<列>_pct_city の 3 列を作る。
   rank_by は列の名前から順位の式への対応 (percentile の rank_by)。
   表に prefecture_code と city_code の列があること #}
{% macro percentile_columns(columns, rank_by={}) -%}
{%- for c in columns %}
    {{ percentile(c, none, rank_by.get(c)) }} as {{ c }}_pct_national,
    {{ percentile(c, 'prefecture_code', rank_by.get(c)) }} as {{ c }}_pct_prefecture,
    {{ percentile(c, 'city_code', rank_by.get(c)) }} as {{ c }}_pct_city{{ "," if not loop.last }}
{%- endfor %}
{%- endmacro %}
