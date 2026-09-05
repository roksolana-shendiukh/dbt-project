{% macro generate_sk(column_name) %}
    to_hex(md5(cast({{ column_name }} as string)))
{% endmacro %}