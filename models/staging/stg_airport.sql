select
    airport_id,
    city_id,
    airport_code

from {{ source('airshero_landing', 'dbo_Airport') }}