{{ 
  config(
    materialized = 'incremental',
    unique_key = 'LISTING_ID'
  ) 
}}

select *
from (
    select 
        LISTING_ID,
        HOST_ID,
        {{ trimmer('PROPERTY_TYPE') }} as LISTING_NAME,
        COUNTRY,
        ACCOMMODATES,
        PRICE_PER_NIGHT,
        {{ tag_listings('PRICE_PER_NIGHT') }} as PRICE_TAG,
        ROOM_TYPE,
        CREATED_AT,

        -- Dedup logic
        row_number() over (
            partition by LISTING_ID
            order by CREATED_AT desc
        ) as rn

    from {{ ref('bronze_listings') }}

    {% if is_incremental() %}
      where CREATED_AT >= (
            select max(CREATED_AT) from {{ this }}
      )
    {% endif %}
)
where rn = 1
