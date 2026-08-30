select
    flight_operation_state_id,
    flight_operation_state_description

from {{ source('airshero_landing', 'dbo_FlightOperationState') }}