select
    country_id,
    country_name

from {{ source('airshero_landing', 'dbo_Country')}}