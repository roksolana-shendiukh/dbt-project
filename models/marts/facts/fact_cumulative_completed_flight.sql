{{
    config(
        materialized='table',
        partition_by={
            "field": "departs_date",
            "data_type": "date"
        },
        cluster_by=["dim_flight_sk", "dim_aircraft_sk"]
    )
}}

select
    completed_flight_sk,
    aircraft_sk as dim_aircraft_sk,
    flight_sk as dim_flight_sk,
    departs_date,
    flight_start_date_id as dim_flight_start_date_id,
    departs_date_id as dim_departs_date_id,
    actual_departure_date_id as dim_actual_departure_date_id,
    actual_arrival_date_id,
    planned_departure_time,
    planned_arrival_time,
    actual_departure_time,
    actual_arrival_time,
    departure_deviation_from_schedule_m,
    arrival_deviation_from_schedule_m,
    departure_deviation_from_schedule_m <= 15 as is_on_time,
    case
        when departure_deviation_from_schedule_m < 0 then 'early'
        when departure_deviation_from_schedule_m <= 15 then 'on_time'
        when departure_deviation_from_schedule_m <= 60 then 'delay_15_60m'
        else 'delay_over_60m'
    end as delay_bucket,
    duration_of_boarding_m,
    duration_of_baggage_landing_m,
    count_of_tickets_sold,
    tickets_revenue,
    baggage_revenue,
    baggage_surcharges_revenue,
    count_of_ordered_baggage_unit,
    count_of_actual_baggage_unit,
    count_of_registered_passenger,
    total_actual_weight_of_baggage,
    occupancy_rate,
    scheduled_flight_duration_h,
    actual_flight_duration_h,
    actual_duration_difference_h

from {{ ref('int_fact_cumulative_completed_flight') }}