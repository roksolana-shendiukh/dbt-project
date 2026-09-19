with ordered_baggage as (

    select
        fo.flight_operation_id,
        sum(bpf.baggage_price * bof.baggage_quantity) as baggage_revenue,
        sum(bof.baggage_quantity) as count_of_ordered_baggage_unit

    from {{ ref('stg_flight_operation') }} as fo
    left join {{ ref('stg_scheduled_flight') }} as sf
        on sf.schedule_flight_id = fo.schedule_flight_id
    left join {{ ref('stg_flight_price') }} as fp
        on fp.schedule_flight_id = sf.schedule_flight_id
    left join {{ ref('stg_booking_item') }} as bi
        on bi.flight_price_id = fp.flight_price_id
    left join {{ ref('stg_baggage_option_in_flight') }} as bof
        on bof.booking_item_id = bi.booking_item_id
    left join {{ ref('stg_baggage_pricing_in_flight') }} as bpf
        on bpf.baggage_pricing_in_flight_id = bof.baggage_pricing_in_flight_id
    group by fo.flight_operation_id

),

actual_baggage as (

    select
        fo.flight_operation_id,
        count(distinct bu.baggage_unit_id) as count_of_actual_baggage_unit,
        sum(bu.baggage_unit_weight_kg) as total_actual_weight_of_baggage,
        sum(cp.checkin_payment_amount) as baggage_surcharges_revenue

    from {{ ref('stg_flight_operation') }} as fo
    left join {{ ref('stg_checkin_agent_flight_operation') }} as cafo
        on cafo.flight_operation_id = fo.flight_operation_id
    left join {{ ref('stg_boarding_pass') }} as bp
        on bp.checkin_agent_flight_operation_id = cafo.checkin_agent_flight_operation_id
    left join {{ ref('stg_baggage_unit') }} as bu
        on bu.boarding_pass_id = bp.boarding_pass_id
    left join {{ ref('stg_baggage_unit_checkin_payment') }} as bucp
        on bucp.baggage_unit_id = bu.baggage_unit_id
    left join {{ ref('stg_checkin_payment') }} as cp
        on cp.checkin_payment_id = bucp.checkin_payment_id
    group by fo.flight_operation_id

)

select
    {{ generate_sk('fo.flight_operation_id') }} as flight_operation_sk,
    coalesce(ob.baggage_revenue, 0) as baggage_revenue,
    coalesce(ab.baggage_surcharges_revenue, 0) as baggage_surcharges_revenue,
    coalesce(ob.count_of_ordered_baggage_unit, 0) as count_of_ordered_baggage_unit,
    coalesce(ab.count_of_actual_baggage_unit, 0) as count_of_actual_baggage_unit,
    coalesce(ab.total_actual_weight_of_baggage, 0) as total_actual_weight_of_baggage

from {{ ref('stg_flight_operation') }} as fo
left join ordered_baggage as ob
    on ob.flight_operation_id = fo.flight_operation_id
left join actual_baggage as ab
    on ab.flight_operation_id = fo.flight_operation_id