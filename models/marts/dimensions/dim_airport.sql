with airports as (

    select
        departs_airport_sk as airport_sk,
        departs_airport_code as code,
        departs_airport_bk as airport_bk,
        departs_city_name as city,
        departs_country_name as country

    from {{ ref('int_route_prepared') }}

    union distinct

    select
        arrival_airport_sk as airport_sk,
        arrives_airport_code as code,
        arrival_airport_bk as airport_bk,
        arrives_city_name as city,
        arrives_country_name as country

    from {{ ref('int_route_prepared') }}

)

select distinct
    airport_sk as dim_airport_sk,
    code,
    airport_bk,
    city,
    country

from airports