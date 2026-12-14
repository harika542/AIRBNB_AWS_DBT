{% set incremental_flag=1 %}
{% set incremental_col='CREATED_AT' %}


SELECT * FROM {{ source('staging','hosts') }}

{% if incremental_flag == 1 %}
WHERE {{ incremental_col }} > (SELECT MAX({{ incremental_col }}) FROM {{ ref("bronze_bookings")}})
{% endif %}