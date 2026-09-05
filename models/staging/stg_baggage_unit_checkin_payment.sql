select
    baggage_unit_id,
    checkin_payment_id

from {{ source('airshero_landing', 'dbo_BaggageUnitCheckInPayment') }}