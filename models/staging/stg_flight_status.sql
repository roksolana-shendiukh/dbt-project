select
    flight_status_id,
    flight_status_name

from {{ source('airshero_landing', 'dbo_FlightStatus') }}