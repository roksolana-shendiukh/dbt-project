select
    day_schedule_id,
    flight_schedule_id

from {{ source('airshero_landing', 'dbo_FlightScheduleDaySchedule') }}