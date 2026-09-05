select
    route_id,
    departs_airport_id,
    arrives_airport_id,
    flight_range

from {{ source('airshero_landing', 'dbo_Route') }}