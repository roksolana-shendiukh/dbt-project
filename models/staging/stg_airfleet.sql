select
    airfleet_id,
    airfleet_manufacturer_id,
    aircraft_range_km,
    aircraft_model,
    seat_capacity,
    baggage_capacity,
    aircraft_fuel_consumption

from {{ source('airshero_landing', 'dbo_Airfleet') }}