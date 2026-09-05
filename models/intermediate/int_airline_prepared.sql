select
    {{ generate_sk('al.iata_code') }} as airline_sk,
    al.airline_id as airline_bk,
    al.airline_name,
    al.iata_code,
    {{ generate_sk('a.alliance_name') }} as alliance_sk,
    a.alliance_name,
    a.alliance_founded_year as founded_year

from {{ ref('stg_airline') }} as al
left join {{ ref('stg_alliance') }} as a
    on al.alliance_id = a.airline_alliance_id