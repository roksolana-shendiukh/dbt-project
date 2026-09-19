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
    {{ generate_sk('fo.flight_operation_id') }} as completed_flight_sk,

    ap.aircraft_sk,
    fp.flight_sk,
    sf.departs_date,

    cast(format_date('%Y%m%d', sf.sales_start_date) as int64) as flight_start_date_id,
    cast(format_date('%Y%m%d', sf.departs_date) as int64) as departs_date_id,
    cast(format_date('%Y%m%d', date(fo.actual_departure_date_time)) as int64) as actual_departure_date_id,
    cast(format_date('%Y%m%d', date(fo.actual_arrival_date_time)) as int64) as actual_arrival_date_id,

    sch.schedule_departure_time as planned_departure_time,
    sch.schedule_arrival_time as planned_arrival_time,
    time(fo.actual_departure_date_time) as actual_departure_time,
    time(fo.actual_arrival_date_time) as actual_arrival_time,

    datetime_diff(fo.actual_departure_date_time, datetime(sf.departs_date, sch.schedule_departure_time), minute) as departure_deviation_from_schedule_m,
    datetime_diff(fo.actual_arrival_date_time, datetime(sf.departs_date, sch.schedule_arrival_time), minute) as arrival_deviation_from_schedule_m,

    datetime_diff(fo.boarding_end_datetime, fo.boarding_start_datetime, minute) as duration_of_boarding_m,
    datetime_diff(fo.baggage_loading_end_datetime, fo.baggage_loading_start_datetime, minute) as duration_of_baggage_landing_m,

    coalesce(sa.count_of_tickets_sold, 0) as count_of_tickets_sold,
    coalesce(sa.tickets_revenue, 0) as tickets_revenue,
    coalesce(ba.baggage_revenue, 0) as baggage_revenue,
    coalesce(ba.baggage_surcharges_revenue, 0) as baggage_surcharges_revenue,
    coalesce(ba.count_of_ordered_baggage_unit, 0) as count_of_ordered_baggage_unit,
    coalesce(ba.count_of_actual_baggage_unit, 0) as count_of_actual_baggage_unit,
    coalesce(sa.count_of_registered_passenger, 0) as count_of_registered_passenger,
    coalesce(ba.total_actual_weight_of_baggage, 0) as total_actual_weight_of_baggage,
    sa.occupancy_rate,

    round(time_diff(f.flight_duration, time(0,0,0), second) / 3600.0, 2) as scheduled_flight_duration_h,
    round(datetime_diff(fo.actual_arrival_date_time, fo.actual_departure_date_time, minute) / 60.0, 2) as actual_flight_duration_h,
    round(
        (datetime_diff(fo.actual_arrival_date_time, fo.actual_departure_date_time, minute) / 60.0)
        - (time_diff(f.flight_duration, time(0,0,0), second) / 3600.0)
    , 2) as actual_duration_difference_h

from {{ ref('stg_flight_operation') }} as fo
inner join {{ ref('stg_flight_operation_status') }} as fos
    on fos.flight_operation_status_id = fo.flight_operation_status_id
    and fos.flight_operation_status_name = 'Completed'
left join {{ ref('stg_scheduled_flight') }} as sf
    on sf.schedule_flight_id = fo.schedule_flight_id
left join {{ ref('stg_flight') }} as f
    on f.flight_id = sf.flight_id
left join {{ ref('int_flight_prepared') }} as fp
    on fp.flight_bk = f.flight_id
left join {{ ref('stg_airfleet') }} as af
    on af.airfleet_id = f.airfleet_id
left join {{ ref('int_aircraft_prepared') }} as ap
    on ap.aircraft_bk = af.aircraft_model
left join schedule_lookup as sch
    on sch.flight_id = f.flight_id
    and sch.day_name = format_date('%A', date(fo.actual_departure_date_time))
left join {{ ref('int_flight_sales_agg') }} as sa
    on sa.flight_operation_sk = {{ generate_sk('fo.flight_operation_id') }}
left join {{ ref('int_flight_baggage_agg') }} as ba
    on ba.flight_operation_sk = {{ generate_sk('fo.flight_operation_id') }}