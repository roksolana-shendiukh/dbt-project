select
    aircraft_sk as dim_aircraft_sk,
    aircraft_bk,
    model,
    manufacturer,
    range_km,
    seat_capacity,
    baggage_capacity,
    fuel_consumption

from {{ ref('int_aircraft_prepared') }}