select
    schedule_id,
    schedule_departure_time,
    schedule_arrival_time

from {{ source('airshero_landing', 'dbo_Schedule') }}