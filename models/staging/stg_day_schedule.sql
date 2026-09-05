select
    day_schedule_id,
    schedule_id

from {{ source('airshero_landing', 'dbo_DaySchedule') }}