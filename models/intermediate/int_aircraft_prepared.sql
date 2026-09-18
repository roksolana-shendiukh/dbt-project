select
    {{ generate_sk("a.aircraft_model") }} as aircraft_sk,
    a.aircraft_model as aircraft_bk,
    a.aircraft_model as model,
    m.airfleet_manufacturer_name as manufacturer,
    a.aircraft_range_km as range_km,
    a.seat_capacity,
    a.baggage_capacity,
    a.aircraft_fuel_consumption as fuel_consumption

from {{ ref("stg_airfleet") }} as a
left join {{ ref("stg_airfleet_manufacturer") }} as m
    on a.airfleet_manufacturer_id = m.airfleet_manufacturer_id

qualify row_number() over (
    partition by a.aircraft_model
    order by a.airfleet_id
) = 1