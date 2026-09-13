select
    cancellation_stage_sk as dim_cancellation_stage_sk,
    name

from {{ ref('int_cancellation_stage') }}