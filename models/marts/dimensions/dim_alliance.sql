select distinct
    alliance_sk as dim_alliance_sk,
    alliance_name as name,
    founded_year

from {{ ref('int_airline_prepared') }}
where alliance_sk is not null