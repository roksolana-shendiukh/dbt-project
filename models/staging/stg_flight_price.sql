select
    flight_price_id,
    schedule_flight_id,
    ticket_price

from {{ source('airshero_landing', 'dbo_FlightPrice') }}