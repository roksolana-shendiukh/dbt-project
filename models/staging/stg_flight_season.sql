select
    flight_season_id,
    season_start_date,
    season_end_date

from {{ source('airshero_landing', 'dbo_FlightSeason') }}