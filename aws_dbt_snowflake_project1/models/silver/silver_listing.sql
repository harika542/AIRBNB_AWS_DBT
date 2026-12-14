{{ config(materialized='incremental') }}

SELECT
    LISTING_ID,
    HOST_ID,
    PROPERTY_TYPE,
    ROOM_TYPE,
    CITY,
    COUNTRY,
    ACCOMMODATES,
    BEDROOMS,
    BATHROOMS,
    PRICE_PER_NIGHT,
    {{ tag('cast(price_per_night as int)')}} AS PRICE_PER_NIGHT_TAG,
    CREATED_AT
FROM {{ ref("bronze_listings")}}