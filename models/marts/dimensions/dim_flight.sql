select
    flight_sk as dim_flight_sk,
    flight_bk,
    flight_number,
    flight_duration,
    route_sk as dim_route_sk,
    airline_sk as dim_airline_sk

from {{ ref('int_flight_prepared') }}