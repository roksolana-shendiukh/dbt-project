select
    {{ generate_sk('flight_operation_state_description') }} as cancellation_reason_sk,
    flight_operation_state_description as description

from {{ ref('stg_flight_operation_state') }}