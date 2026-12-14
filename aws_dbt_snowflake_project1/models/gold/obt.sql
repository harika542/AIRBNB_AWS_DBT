{% set configs = [
    {
        "table": ref("silver_bookings"),
        "columns": "silver_bookings.BOOKING_ID, silver_bookings.LISTING_ID, silver_bookings.BOOKING_DATE, silver_bookings.TOTAL_AMOUNT, silver_bookings.BOOKING_STATUS, silver_bookings.CREATED_AT AS BOOKING_CREATED_AT",
        "alias": "silver_bookings"
    },
    {
        "table": "(SELECT * FROM " ~ ref("dim_listings") ~ " WHERE DBT_VALID_TO = TO_DATE('9999-12-31') QUALIFY ROW_NUMBER() OVER (PARTITION BY LISTING_ID ORDER BY DBT_VALID_FROM DESC, LISTING_CREATED_AT DESC) = 1)",
        "columns": "dim_listings.HOST_ID, dim_listings.PROPERTY_TYPE, dim_listings.ROOM_TYPE, dim_listings.CITY, dim_listings.COUNTRY, dim_listings.ACCOMMODATES, dim_listings.BEDROOMS, dim_listings.BATHROOMS, dim_listings.PRICE_PER_NIGHT, dim_listings.PRICE_PER_NIGHT_TAG, dim_listings.LISTING_CREATED_AT",
        "alias": "dim_listings",
        "join_condition": "silver_bookings.listing_id = dim_listings.listing_id"
    },
    {
        "table": "(SELECT * FROM " ~ ref("dim_hosts") ~ " WHERE DBT_VALID_TO = TO_DATE('9999-12-31') QUALIFY ROW_NUMBER() OVER (PARTITION BY HOST_ID ORDER BY DBT_VALID_FROM DESC, HOST_CREATED_AT DESC) = 1)",
        "columns": "dim_hosts.HOST_NAME, dim_hosts.HOST_SINCE, dim_hosts.IS_SUPERHOST, dim_hosts.RESPONSE_RATE, dim_hosts.RESPONSE_RATE_QUALITY, dim_hosts.HOST_CREATED_AT",
        "alias": "dim_hosts",
        "join_condition": "dim_listings.host_id = dim_hosts.host_id"
    }
] %}

{% set selected_configs = configs | selectattr("columns") | list %}

SELECT
{% for config in selected_configs %}
    {{ config.columns }}{% if not loop.last %},{% endif %}
{% endfor %}
FROM
{% for config in configs %}
{% if loop.first %}
    {{ config.table }} AS {{ config.alias }}
{% else %}
        LEFT JOIN {{ config.table }} AS {{ config.alias }}
        ON {{ config.join_condition }}
{% endif %}
{% endfor %}