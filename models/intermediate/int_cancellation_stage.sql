select
    {{ generate_sk('flight_status_name') }} as cancellation_stage_sk,
    flight_status_name as name

from {{ ref('stg_flight_status') }}

union all

select
    {{ generate_sk('flight_operation_status_name') }} as cancellation_stage_sk,
    flight_operation_status_name as name

from {{ ref('stg_flight_operation_status') }}