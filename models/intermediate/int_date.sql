{% set start_date_query %}
    select min(departs_date) as min_date
    from {{ ref('stg_scheduled_flight') }}
{% endset %}

{% set start_date = run_query(start_date_query).columns[0].values()[0] %}

with date_spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="cast('" ~ start_date ~ "' as date)",
        end_date="date_add(cast('" ~ start_date ~ "' as date), interval 10 year)"
    ) }}

)

select
    cast(format_date('%Y%m%d', date_day) as int64) as date_id,
    date_day as date_actual,
    extract(day from date_day) as day_number,
    format_date('%A', date_day) as day_name,
    extract(month from date_day) as month_number,
    format_date('%B', date_day) as month_name,
    extract(quarter from date_day) as quarter,
    extract(year from date_day) as year

from date_spine