select
    flight_operation_id,
    schedule_flight_id,
    flight_operation_status_id,
    flight_operation_state_id,
    actual_departure_date_time,
    actual_arrival_date_time,

    {{ reconstruct_datetime('boarding_start_time', 'actual_departure_date_time') }} as boarding_start_datetime,
    {{ reconstruct_datetime('boarding_end_time', 'actual_departure_date_time') }} as boarding_end_datetime,
    {{ reconstruct_datetime('baggage_loading_start_time', 'actual_departure_date_time') }} as baggage_loading_start_datetime,
    {{ reconstruct_datetime('baggage_loading_end_time', 'actual_departure_date_time') }} as baggage_loading_end_datetime

from {{ source('airshero_landing', 'dbo_FlightOperation') }}