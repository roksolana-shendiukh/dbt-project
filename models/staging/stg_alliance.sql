select
    airline_alliance_id,
    alliance_name,
    alliance_founded_year

from {{ source('airshero_landing', 'dbo_Alliance') }}