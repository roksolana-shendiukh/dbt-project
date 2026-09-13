select distinct
    {{ generate_sk("concat('Q', cast(extract(quarter from departs_date) as string), cast(extract(year from departs_date) as string))") }} as quarter_sk,
    concat('Q', cast(extract(quarter from departs_date) as string)) as quarter,
    extract(year from departs_date) as year

from {{ ref('stg_scheduled_flight') }}
where departs_date < current_date()