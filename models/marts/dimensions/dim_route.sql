select
    route_sk as dim_route_sk,
    route_bk,
    flight_range,
    departs_airport_sk as dim_departs_airport_sk,
    arrival_airport_sk as dim_arrival_airport_sk

from {{ ref('int_route_prepared') }}