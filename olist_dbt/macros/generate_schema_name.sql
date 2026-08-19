{#
  覆寫 dbt 預設的資料集命名邏輯。
  預設會產生「<target_schema>_<custom_schema>」這種前綴名(例如 analytics_staging),
  這裡改成「直接用我們指定的 custom schema」,得到乾淨的資料集名:
      staging / intermediate / marts
  作品集展示時 BigQuery 裡的資料集一目了然。
#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
