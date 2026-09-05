select
    baggage_option_in_flight_id,
    booking_item_id,
    baggage_pricing_in_flight_id,
    baggage_quantity

from {{ source('airshero_landing', 'dbo_BaggageOptionInFlight') }}