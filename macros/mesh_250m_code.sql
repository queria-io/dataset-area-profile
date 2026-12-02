{# 経緯度から 250m メッシュ (4 分の 1 地域メッシュ) のコード (10 桁)。250m メッシュは緯度 7.5 秒 (1/480 度)・
   経度 11.25 秒 (1/320 度)。y・x は緯度 0 度・経度 100 度からの行と列 (1 次メッシュは 320 行・320 列)。
   1 次 (緯度 2 桁・経度 2 桁) + 2 次 (各 1 桁、8 分割) + 3 次 (各 1 桁、10 分割) + 500m・250m (各 2 分割、
   1=南西 2=南東 3=北西 4=北東) #}
{% macro mesh_250m_code(longitude, latitude) -%}
{%- set y = "floor(" ~ latitude ~ " * 480)::bigint" -%}
{%- set x = "floor((" ~ longitude ~ " - 100) * 320)::bigint" -%}
(
    lpad(cast({{ y }} // 320 as varchar), 2, '0')
    || lpad(cast({{ x }} // 320 as varchar), 2, '0')
    || cast(({{ y }} % 320) // 40 as varchar)
    || cast(({{ x }} % 320) // 40 as varchar)
    || cast(({{ y }} % 40) // 4 as varchar)
    || cast(({{ x }} % 40) // 4 as varchar)
    || cast(1 + ({{ x }} % 4) // 2 + 2 * (({{ y }} % 4) // 2) as varchar)
    || cast(1 + {{ x }} % 2 + 2 * ({{ y }} % 2) as varchar)
)
{%- endmacro %}

{# 店舗・施設の種類。産業分類の中分類 (2 桁) から。町丁目とメッシュの表が同じ区分で数える #}
{% macro facility_category(industry_code) -%}
case
    when {{ industry_code }} in ('76', '77') then 'food'
    when {{ industry_code }} in ('56', '58') then 'grocery'
    when {{ industry_code }} in ('57', '59', '60') then 'shopping'
    when {{ industry_code }} in ('83', '84', '85') then 'medical'
    when {{ industry_code }} in ('81', '82') then 'education'
end
{%- endmacro %}
