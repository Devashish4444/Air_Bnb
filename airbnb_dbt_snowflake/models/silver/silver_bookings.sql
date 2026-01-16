{{config(materialized = 'incremental', unique_key='BOOKING_ID')}} --added unique_key for upsert capability


select 
BOOKING_ID,
LISTING_ID,
BOOKING_DATE,
{{ multiply('NIGHTS_BOOKED', 'BOOKING_AMOUNT', 2) }} + CLEANING_FEE + SERVICE_FEE as TOTAL_AMOUNT, -- used multiply macro to calculate total amount
BOOKING_STATUS,
CREATED_AT

 from {{ ref('bronze_bookings') }}




