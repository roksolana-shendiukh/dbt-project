select
    schedule_flight_id,
    flight_id,
    flight_schedule_id,
    flight_status_id,
    departs_date,
    sales_start_date,
    updated_at

from {{ source('airshero_landing', 'dbo_ScheduledFlight') }}