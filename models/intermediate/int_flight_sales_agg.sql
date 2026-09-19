with tickets as (

    select
        sf.schedule_flight_id,
        count(distinct bi.booking_item_id) as count_of_tickets_sold,
        sum(fp.ticket_price) as tickets_revenue

    from {{ ref('stg_scheduled_flight') }} as sf
    left join {{ ref('stg_flight_price') }} as fp
        on fp.schedule_flight_id = sf.schedule_flight_id
    left join {{ ref('stg_booking_item') }} as bi
        on bi.flight_price_id = fp.flight_price_id
    group by sf.schedule_flight_id

),

passengers as (

    select
        fo.flight_operation_id,
        count(distinct bp.boarding_pass_id) as count_of_registered_passenger

    from {{ ref('stg_flight_operation') }} as fo
    left join {{ ref('stg_checkin_agent_flight_operation') }} as cafo
        on cafo.flight_operation_id = fo.flight_operation_id
    left join {{ ref('stg_boarding_pass') }} as bp
        on bp.checkin_agent_flight_operation_id = cafo.checkin_agent_flight_operation_id
    group by fo.flight_operation_id

)

select
    {{ generate_sk('fo.flight_operation_id') }} as flight_operation_sk,
    t.count_of_tickets_sold,
    t.tickets_revenue,
    p.count_of_registered_passenger,
    round(p.count_of_registered_passenger * 100.0 / nullif(ap.seat_capacity, 0), 2) as occupancy_rate

from {{ ref('stg_flight_operation') }} as fo
left join {{ ref('stg_scheduled_flight') }} as sf
    on sf.schedule_flight_id = fo.schedule_flight_id
left join tickets as t
    on t.schedule_flight_id = fo.schedule_flight_id
left join passengers as p
    on p.flight_operation_id = fo.flight_operation_id
left join {{ ref('stg_flight') }} as f
    on f.flight_id = sf.flight_id
left join {{ ref('stg_airfleet') }} as af
    on af.airfleet_id = f.airfleet_id
left join {{ ref('int_aircraft_prepared') }} as ap
    on ap.aircraft_bk = af.aircraft_model