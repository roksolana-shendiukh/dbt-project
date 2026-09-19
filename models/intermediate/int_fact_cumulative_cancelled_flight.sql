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

),

base as (

    select
        sf.schedule_flight_id,
        sf.flight_id,
        sf.updated_at,
        sf.sales_start_date,
        sf.departs_date,
        fo.flight_operation_id,
        fo.boarding_start_datetime,
        fo.boarding_end_datetime,
        fo.baggage_loading_start_datetime,
        fo.baggage_loading_end_datetime,
        fos.flight_operation_state_description

    from {{ ref('stg_scheduled_flight') }} as sf
    inner join {{ ref('stg_flight_status') }} as fst
        on fst.flight_status_id = sf.flight_status_id
        and fst.flight_status_name = 'Cancelled'
    left join {{ ref('stg_flight_operation') }} as fo
        on fo.schedule_flight_id = sf.schedule_flight_id
    left join {{ ref('stg_flight_operation_state') }} as fos
        on fos.flight_operation_state_id = fo.flight_operation_state_id

),

previous_cancelled as (

    select
        b1.schedule_flight_id,
        max(sf2.updated_at) as previous_cancelled_date

    from base as b1
    left join {{ ref('stg_scheduled_flight') }} as sf2
        on sf2.flight_id = b1.flight_id
        and sf2.updated_at < b1.updated_at
    inner join {{ ref('stg_flight_status') }} as fst2
        on fst2.flight_status_id = sf2.flight_status_id
        and fst2.flight_status_name = 'Cancelled'
    group by b1.schedule_flight_id

)

select
    {{ generate_sk('b.schedule_flight_id') }} as cancelled_flight_sk,

    f.flight_sk,
    date(b.updated_at) as cancelled_date,

    cast(format_date('%Y%m%d', b.departs_date) as int64) as departs_date_id,
    cast(format_date('%Y%m%d', date(b.updated_at)) as int64) as cancelled_date_id,
    cast(format_date('%Y%m%d', b.sales_start_date) as int64) as flight_start_date_id,
    cast(format_date('%Y%m%d', coalesce(pc.previous_cancelled_date, date(b.updated_at))) as int64) as previous_cancelled_date_id,

    time(b.updated_at) as cancelled_time,
    sch.schedule_departure_time as departs_time,

    coalesce(
        {{ generate_sk('b.flight_operation_state_description') }},
        {{ generate_sk("'Cancelled by airline manager'") }}
    ) as cancellation_reason_sk,

    case
        when b.updated_at < b.sales_start_date
            then {{ generate_sk("'Auto-scheduled'") }}
        when b.updated_at >= b.sales_start_date and b.flight_operation_id is null
            then {{ generate_sk("'Scheduled'") }}
        when b.boarding_start_datetime is not null and b.boarding_end_datetime is null
            then {{ generate_sk("'Boarding'") }}
        when b.baggage_loading_start_datetime is not null and b.baggage_loading_end_datetime is null
            then {{ generate_sk("'Baggage Loading'") }}
        else {{ generate_sk("'Scheduled'") }}
    end as cancellation_stage_sk,

    date_diff(b.departs_date, date(b.updated_at), day) as days_before_departure_cancelled,
    date_diff(date(b.updated_at), b.sales_start_date, day) as sales_duration_days,

    coalesce(sa.count_of_tickets_sold, 0) as count_of_tickets_sold,
    coalesce(sa.tickets_revenue, 0) as tickets_revenue,
    coalesce(ba.baggage_revenue, 0) as baggage_revenue,
    coalesce(ba.count_of_ordered_baggage_unit, 0) as count_of_ordered_baggage_unit

from base as b
left join {{ ref('int_flight_prepared') }} as f
    on f.flight_bk = b.flight_id
left join schedule_lookup as sch
    on sch.flight_id = b.flight_id
    and sch.day_name = format_date('%A', b.departs_date)
left join previous_cancelled as pc
    on pc.schedule_flight_id = b.schedule_flight_id
left join {{ ref('int_flight_sales_agg') }} as sa
    on sa.flight_operation_sk = {{ generate_sk('b.flight_operation_id') }}
left join {{ ref('int_flight_baggage_agg') }} as ba
    on ba.flight_operation_sk = {{ generate_sk('b.flight_operation_id') }}