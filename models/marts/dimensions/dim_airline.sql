select
    airline_sk as dim_airline_sk,
    airline_bk,
    airline_name,
    iata_code,
    alliance_sk as dim_alliance_sk

from {{ ref('int_airline_prepared') }}