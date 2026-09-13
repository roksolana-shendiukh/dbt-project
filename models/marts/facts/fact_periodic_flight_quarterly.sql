select
    periodic_flight_sk,
    quarter_sk as dim_quarter_sk,
    flight_sk as dim_flight_sk,
    scheduled_flights_count,
    cancelled_flights_count,
    early_departure_count,
    delayed_departure_count,
    full_flights_count,
    avg_flight_duration_h,
    avg_departure_deviation_m,
    avg_arrival_deviation_m,
    avg_occupancy_rate,
    avg_baggage_weight_kg,
    max_departure_delay_m

from {{ ref('int_fact_periodic_flight_quarterly') }}