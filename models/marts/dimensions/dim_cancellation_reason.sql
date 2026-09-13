select
    cancellation_reason_sk as dim_cancellation_reason_sk,
    description

from {{ ref('int_cancellation_reason') }}