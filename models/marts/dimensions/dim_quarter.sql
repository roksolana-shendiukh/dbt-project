select
    quarter_sk as dim_quarter_sk,
    quarter,
    year

from {{ ref('int_quarter_prepared') }}