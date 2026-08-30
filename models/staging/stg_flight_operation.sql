select
    flight_operation_id,
    schedule_flight_id,
    flight_operation_status_id,
    flight_operation_state_id,
    actual_departure_date_time,
    actual_arrival_date_time,

    parse_time('%H:%M:%E2S', format_time('%H:%M:%E2S', boarding_start_time)) as boarding_start_time,
    parse_time('%H:%M:%E2S', format_time('%H:%M:%E2S', boarding_end_time)) as boarding_end_time,
    parse_time('%H:%M:%E2S', format_time('%H:%M:%E2S', baggage_loading_start_time)) as baggage_loading_start_time,
    parse_time('%H:%M:%E2S', format_time('%H:%M:%E2S', baggage_loading_end_time)) as baggage_loading_end_time

from {{ source('airshero_landing', 'dbo_FlightOperation') }}