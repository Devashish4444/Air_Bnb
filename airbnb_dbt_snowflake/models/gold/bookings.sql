{{ 
  config(
    materialized='incremental',   
    unique_key='BOOKING_ID'       
  ) 
}}

WITH bookings_dedup AS (

    SELECT 
        BOOKING_ID,
        BOOKING_DATE,
        BOOKING_STATUS,
        BOOKING_CREATED_AT
    FROM {{ ref('obt') }}
    
    {% if is_incremental() %}
        WHERE BOOKING_CREATED_AT > (
            SELECT COALESCE(MAX(BOOKING_CREATED_AT), '1900-01-01')
            FROM {{ this }}
        )
    {% endif %}
    
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY BOOKING_ID
        ORDER BY BOOKING_CREATED_AT DESC
    ) = 1

)

SELECT *
FROM bookings_dedup
