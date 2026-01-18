{{ 
  config(
    materialized='incremental', 
    unique_key='HOST_ID'         
  ) 
}}

WITH hosts_dedup AS (

    SELECT 
        HOST_ID,
        HOST_NAME,
        HOST_STATUS,
        IS_SUPERHOST,
        RESPONSE_CATEGORY,
        HOST_CREATED_AT
    FROM {{ ref('obt') }}
    
    {% if is_incremental() %}
        WHERE HOST_CREATED_AT > COALESCE(
            (SELECT MAX(HOST_CREATED_AT) FROM {{ this }}),
            '1900-01-01'
        )
    {% endif %}
    
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY HOST_ID
        ORDER BY HOST_CREATED_AT DESC
    ) = 1

)

SELECT *
FROM hosts_dedup
