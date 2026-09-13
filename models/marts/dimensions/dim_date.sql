select
    date_id as dim_date_id,
    day_number,
    day_name,
    month_name as month,
    concat('Q', cast(quarter as string)) as quarter,
    year

from {{ ref('int_date') }}