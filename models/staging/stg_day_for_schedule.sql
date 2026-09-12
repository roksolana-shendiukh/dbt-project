select
    day_id,
    day_name

from {{ source('airshero_landing', 'dbo_DayForSchedule') }}