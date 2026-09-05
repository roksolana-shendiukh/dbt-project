select
    airfleet_manufacturer_id,
    airfleet_manufacturer_name

from {{ source('airshero_landing', 'dbo_AirfleetManufacturer') }}