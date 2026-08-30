select
    baggage_pricing_in_flight_id,
    baggage_price

from {{ source('airshero_landing', 'dbo_BaggagePricingInFlight') }}