select
    flight_schedule_id,
    flight_season_id,
    flight_id

from {{ source('airshero_landing', 'dbo_FlightSchedule') }}