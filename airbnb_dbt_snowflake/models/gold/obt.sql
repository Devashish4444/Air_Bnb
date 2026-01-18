{% set configs = [          
    {
        "table": "AIRBNB.SILVER.silver_bookings",
        "columns": [
            "BOOKING_ID",
            "BOOKING_DATE",
            "TOTAL_AMOUNT",
            "BOOKING_STATUS",
            "silver_bookings.CREATED_AT as booking_created_at"
        ],
        "alias": "silver_bookings"
    },
    {
        "table": "AIRBNB.SILVER.silver_listings",
        "columns": [
            "LISTING_NAME",
            "silver_listings.LISTING_ID",
            "COUNTRY",
            "ACCOMMODATES",
            "PRICE_PER_NIGHT",
            "PRICE_TAG",
            "ROOM_TYPE",
            "silver_listings.CREATED_AT as listing_created_at"
        ],
        "alias": "silver_listings",
        "join_condition": "silver_bookings.LISTING_ID = silver_listings.LISTING_ID"
    },
    {
        "table": "AIRBNB.SILVER.silver_hosts",
        "columns": [
            "HOST_SINCE",
            "silver_hosts.HOST_ID",
            "HOST_NAME",
            "HOST_STATUS",
            "IS_SUPERHOST",
            "RESPONSE_RATE",
            "RESPONSE_CATEGORY",
            "silver_hosts.CREATED_AT as host_created_at"
        ],
        "alias": "silver_hosts",
        "join_condition": "silver_hosts.HOST_ID = silver_listings.HOST_ID"
    }
] %}


{{ config(materialized='table') }}

{#- Build a comma-separated string of all columns manually -#}
{% set all_columns = [] %}
{% for config in configs %}
    {% for col in config['columns'] %}
        {% do all_columns.append(col) %}
    {% endfor %}
{% endfor %}

SELECT {{ all_columns | join(', ') }}

FROM
{% for config in configs %}
    {% if loop.first %}
        {{ config['table'] }} AS {{ config['alias'] }}
    {% else %}
        LEFT JOIN {{ config['table'] }} AS {{ config['alias'] }} ON {{ config['join_condition'] }}
    {% endif %}
{% endfor %}



