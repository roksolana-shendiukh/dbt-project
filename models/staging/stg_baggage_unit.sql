select
    baggage_unit_id,
    boarding_pass_id,
    baggage_unit_weight_kg

from {{ source('airshero_landing', 'dbo_BaggageUnit') }}