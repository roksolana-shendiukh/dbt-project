select
    airline_id,
    country_id,
    alliance_id,
    airline_name,
    iata_code

from {{ source('airshero_landing', 'dbo_Airline') }}