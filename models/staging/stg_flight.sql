select
    flight_id,
    airline_id,
    airfleet_id,
    route_id,
    flight_duration,
    flight_number

from {{ source('airshero_landing', 'dbo_Flight') }}