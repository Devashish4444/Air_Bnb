{% set configs = [          
    {
        "table": "AIRBNB.GOLD.obt",
        "columns":[
            "BOOKING_ID",
            "LISTING_ID",
            "HOST_ID",
            "total_amount",
            "ACCOMMODATES",
            "PRICE_PER_NIGHT",
            "RESPONSE_RATE",
        ],
        "alias": "gold_obt"
    },
    {
        "table": "AIRBNB.GOLD.dim_listings",
        "alias": "dim_listings",
        "join_condition": "gold_obt.LISTING_ID = dim_listings.LISTING_ID"
    },
    {
        "table": "AIRBNB.GOLD.dim_hosts",
        "alias": "dim_hosts",
        "join_condition": "dim_listings.HOST_ID = dim_hosts.HOST_ID"
    }
] %}


SELECT
{% for col in configs[0]['columns'] %}
    {{ configs[0]['alias'] }}.{{ col }}{% if not loop.last %},{% endif %}
{% endfor %}

FROM
{% for config in configs %}
    {% if loop.first %}
        {{ config['table'] }} AS {{ config['alias'] }}
    {% else %}
        LEFT JOIN {{ config['table'] }} AS {{ config['alias'] }}
            ON {{ config['join_condition'] }}
    {% endif %}
{% endfor %}


    /* select 
    *
    FROM gold_obt

    LEFT JOIN gold_listings as gold_listings
    ON gold_obt.LISTING_ID = gold_listings.LISTING_ID

    LEFT JOIN gold_hosts as gold_hosts
    ON gold_hosts.HOST_ID = gold_listings.HOST_ID
    */