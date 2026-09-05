select
    booking_item_id,
    flight_price_id

from {{ source('airshero_landing', 'dbo_BookingItem') }}