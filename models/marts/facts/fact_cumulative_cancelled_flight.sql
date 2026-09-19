{{
    config(
        materialized='table',
        partition_by={
            "field": "cancelled_date",
            "data_type": "date"
        },
        cluster_by=["dim_cancellation_stage_sk"]
    )
}}

select
    cancelled_flight_sk,
    flight_sk as dim_flight_sk,
    cancelled_date,
    departs_date_id as dim_departs_date_id,
    cancelled_date_id as dim_cancelled_date_id,
    flight_start_date_id as dim_flight_start_date_id,
    previous_cancelled_date_id as dim_previous_cancelled_date_id,
    cancelled_time,
    departs_time,
    cancellation_reason_sk as dim_cancellation_reason_sk,
    cancellation_stage_sk as dim_cancellation_stage_sk,
    days_before_departure_cancelled,
    sales_duration_days,
    count_of_tickets_sold,
    tickets_revenue,
    baggage_revenue,
    count_of_ordered_baggage_unit

from {{ ref('int_fact_cumulative_cancelled_flight') }}