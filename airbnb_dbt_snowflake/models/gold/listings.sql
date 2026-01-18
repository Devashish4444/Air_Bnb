{{ 
  config(
    materialized='incremental',   
    unique_key='LISTING_ID'       
  ) 
}}

WITH listings_dedup AS (

    SELECT 
        HOST_ID,
        LISTING_ID,
        LISTING_NAME,
        COUNTRY,
        PRICE_TAG,
        ROOM_TYPE,
        LISTING_CREATED_AT
    FROM {{ ref('obt') }}
    
    {% if is_incremental() %}
        WHERE LISTING_CREATED_AT > COALESCE(
            (SELECT MAX(LISTING_CREATED_AT) FROM {{ this }}),
            '1900-01-01'
        )
    {% endif %}
    
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY LISTING_ID
        ORDER BY LISTING_CREATED_AT DESC
    ) = 1

)

SELECT *
FROM listings_dedup
