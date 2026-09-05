select
    {{ generate_sk('f.flight_id') }} as flight_sk,
    f.flight_id as flight_bk,
    f.flight_number,
    f.flight_duration,

    r.route_sk,
    r.departs_airport_code,
    r.departs_city_name,
    r.departs_country_name,
    r.arrives_airport_code,
    r.arrives_city_name,
    r.arrives_country_name,
    r.flight_range,

    al.airline_sk,
    al.airline_name,
    al.iata_code,
    al.alliance_name,
    al.founded_year
    
from {{ ref('stg_flight') }} as f
left join {{ ref('int_route_prepared') }} as r
    on f.route_id = r.route_bk
left join {{ ref('int_airline_prepared') }} as al
    on f.airline_id = al.airline_bk