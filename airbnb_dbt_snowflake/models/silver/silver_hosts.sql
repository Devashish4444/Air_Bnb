{{ 
  config(
    materialized = 'incremental',
    unique_key = 'HOST_ID'
  ) 
}}

select *
from (
    select 
        HOST_ID,
        REPLACE(HOST_NAME,' ', '_') AS HOST_NAME,
        HOST_SINCE,
        CASE 
            WHEN HOST_SINCE < '2020-01-01' THEN 'Veteran' 
            ELSE 'Novice' 
        END AS HOST_STATUS,
        IS_SUPERHOST,
        RESPONSE_RATE,
        CASE 
            WHEN RESPONSE_RATE > 95 THEN 'EXCELLENT_RESPONSE'
            WHEN RESPONSE_RATE > 80 THEN 'GOOD_RESPONSE'
            WHEN RESPONSE_RATE > 50 THEN 'AVERAGE_RESPONSE'
            ELSE 'POOR_RESPONSE' 
        END AS RESPONSE_CATEGORY,
        CREATED_AT,

        -- Dedup logic
        row_number() over (
            partition by HOST_ID
            order by CREATED_AT desc
        ) as rn

    from {{ ref('bronze_hosts') }}

    {% if is_incremental() %}
      where CREATED_AT >= (
            select max(CREATED_AT) from {{ this }}
      )
    {% endif %}
)
where rn = 1
