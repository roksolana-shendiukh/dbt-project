select
    city_id,
    country_id,
    city_name

from {{ source('airshero_landing', 'dbo_City') }}