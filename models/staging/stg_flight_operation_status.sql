select
    flight_operation_status_id,
    flight_operation_status_name

from {{ source('airshero_landing', 'dbo_FlightOperationStatus') }}