select
    checkin_agent_flight_operation,
    flight_operation_id

from {{ source('airshero_landing', 'dbo_CheckInAgentFlightOperation') }}