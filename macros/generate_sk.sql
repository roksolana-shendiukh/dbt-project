{% macro generate_sk(column_name) %}
    to_hex(md5(coalesce(cast({{ column_name }} as string), '_dbt_utils_surrogate_key_null_')))
{% endmacro %}