with schedule_lookup as (

    select
        fsch.flight_id,
        dfs.day_name,
        sch.schedule_departure_time,
        sch.schedule_arrival_time

    from {{ ref('stg_flight_schedule') }} as fsch
    left join {{ ref('stg_flight_schedule_day_schedule') }} as fsds
        on fsds.flight_schedule_id = fsch.flight_schedule_id
    left join {{ ref('stg_day_schedule') }} as ds
        on ds.day_schedule_id = fsds.day_schedule_id
    left join {{ ref('stg_day_for_schedule') }} as dfs
        on dfs.day_id = ds.day_id
    left join {{ ref('stg_schedule') }} as sch
        on sch.schedule_id = ds.schedule_id

    qualify row_number() over (
        partition by fsch.flight_id, dfs.day_name
        order by fsch.flight_schedule_id desc
    ) = 1

)

select
    {{ generate_sk('concat(qp.quarter_sk, fp.flight_sk)') }} as periodic_flight_sk,
    qp.quarter_sk,
    fp.flight_sk,

    count(distinct sf.schedule_flight_id) as scheduled_flights_count,
    sum(case when fst.flight_status_name = 'Cancelled' then 1 else 0 end) as cancelled_flights_count,

    sum(case
        when fo.flight_operation_id is not null
        and datetime_diff(fo.actual_departure_date_time, datetime(date(fo.actual_departure_date_time), sch.schedule_departure_time), minute) < -10
        then 1 else 0
    end) as early_departure_count,

    sum(case
        when fo.flight_operation_id is not null
        and datetime_diff(fo.actual_departure_date_time, datetime(date(fo.actual_departure_date_time), sch.schedule_departure_time), minute) > 30
        then 1 else 0
    end) as delayed_departure_count,

    round(avg(datetime_diff(fo.actual_arrival_date_time, fo.actual_departure_date_time, minute)) / 60.0, 2) as avg_flight_duration_h,

    round(avg(datetime_diff(fo.actual_departure_date_time, datetime(date(fo.actual_departure_date_time), sch.schedule_departure_time), minute)), 2) as avg_departure_deviation_m,

    round(avg(datetime_diff(fo.actual_arrival_date_time, datetime(date(fo.actual_arrival_date_time), sch.schedule_arrival_time), minute)), 2) as avg_arrival_deviation_m,

    max(datetime_diff(fo.actual_departure_date_time, datetime(date(fo.actual_departure_date_time), sch.schedule_departure_time), minute)) as max_departure_delay_m,

    round(avg(sa.occupancy_rate), 2) as avg_occupancy_rate,

    sum(case when sa.count_of_registered_passenger = ap.seat_capacity then 1 else 0 end) as full_flights_count,

    round(sum(ba.total_actual_weight_of_baggage) / nullif(count(distinct fo.flight_operation_id), 0), 2) as avg_baggage_weight_kg

from {{ ref('stg_scheduled_flight') }} as sf
inner join {{ ref('stg_flight_status') }} as fst
    on fst.flight_status_id = sf.flight_status_id
left join {{ ref('stg_flight') }} as f
    on f.flight_id = sf.flight_id
left join {{ ref('int_flight_prepared') }} as fp
    on fp.flight_bk = f.flight_id
left join {{ ref('stg_airfleet') }} as af
    on af.airfleet_id = f.airfleet_id
left join {{ ref('int_aircraft_prepared') }} as ap
    on ap.aircraft_bk = af.aircraft_model
left join {{ ref('int_quarter_prepared') }} as qp
    on qp.quarter = concat('Q', cast(extract(quarter from sf.departs_date) as string))
    and cast(qp.year as int64) = extract(year from sf.departs_date)
left join {{ ref('stg_flight_operation') }} as fo
    on fo.schedule_flight_id = sf.schedule_flight_id
left join schedule_lookup as sch
    on sch.flight_id = f.flight_id
    and sch.day_name = format_date('%A', sf.departs_date)
left join {{ ref('int_flight_sales_agg') }} as sa
    on sa.flight_operation_sk = {{ generate_sk('fo.flight_operation_id') }}
left join {{ ref('int_flight_baggage_agg') }} as ba
    on ba.flight_operation_sk = {{ generate_sk('fo.flight_operation_id') }}

where sf.departs_date < current_date()

group by
    qp.quarter_sk,
    fp.flight_sk