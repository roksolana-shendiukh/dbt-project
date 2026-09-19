select
    boarding_pass_id,
    checkin_agent_flight_operation_id

from {{ source('airshero_landing', 'dbo_BoardingPass') }}