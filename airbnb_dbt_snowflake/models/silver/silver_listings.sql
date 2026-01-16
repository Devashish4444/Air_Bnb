{{config(materialized = 'incremental', unique_key='Listing_ID')}} --added unique_key for upsert capability


select 
LISTING_ID,
HOST_ID,
{{ trimmer('PROPERTY_TYPE') }} as LISTING_NAME,
COUNTRY,
ACCOMMODATES,
PRICE_PER_NIGHT,
{{ tag_listings('PRICE_PER_NIGHT') }} as PRICE_TAG,
ROOM_TYPE,
CREATED_AT

 from {{ ref('bronze_listings') }}