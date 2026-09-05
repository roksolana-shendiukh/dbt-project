select
    checkin_payment_id,
    checkin_payment_amount

from {{ source('airshero_landing', 'dbo_CheckinInPayment') }}