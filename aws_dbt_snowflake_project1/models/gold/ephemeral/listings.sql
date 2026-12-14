{{
    config(
        materialized='ephemeral'
    )
}}

WITH listings AS 
(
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
   PRICE_PER_NIGHT_TAG,
   CREATED_AT AS LISTING_CREATED_AT
   FROM 
   {{ ref("silver_listing")}}
  QUALIFY ROW_NUMBER() OVER (PARTITION BY LISTING_ID ORDER BY CREATED_AT DESC) = 1
)
SELECT * FROM listings