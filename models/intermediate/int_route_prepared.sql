select
    {{ generate_sk('r.route_id') }} as route_sk,
    r.route_id as route_bk,
    r.flight_range,

    {{ generate_sk('da.airport_code') }} as departs_airport_sk,
    da.airport_code as departs_airport_code,
    dc.city_name as departs_city_name,
    dco.country_name as departs_country_name,
    da.airport_id as departs_airport_bk,

    {{ generate_sk('aa.airport_code') }} as arrival_airport_sk,
    aa.airport_code as arrives_airport_code,
    ac.city_name as arrives_city_name,
    aco.country_name as arrives_country_name,
    aa.airport_id as arrival_airport_bk

from {{ ref('stg_route') }} as r

left join {{ ref('stg_airport') }} as da
    on r.departs_airport_id = da.airport_id
left join {{ ref('stg_city') }} as dc
    on da.city_id = dc.city_id
left join {{ ref('stg_country') }} as dco
    on dc.country_id = dco.country_id

left join {{ ref('stg_airport') }} as aa
    on r.arrives_airport_id = aa.airport_id
left join {{ ref('stg_city') }} as ac
    on aa.city_id = ac.city_id
left join {{ ref('stg_country') }} as aco
    on ac.country_id = aco.country_id