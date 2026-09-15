{% macro reconstruct_datetime(time_col, reference_datetime) %}
    timestamp(datetime(
        if({{ time_col }} > time({{ reference_datetime }}),
           date_sub(date({{ reference_datetime }}), interval 1 day),
           date({{ reference_datetime }})),
        {{ time_col }}
    ))
{% endmacro %}