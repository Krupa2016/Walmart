{{ config(unique_key='store_id') }}

SELECT
    store_id,
    TRIM(store_name) AS store_name,
    INITCAP(TRIM(city)) AS city,
    UPPER(TRIM(province)) AS province,
    UPPER(TRIM(country)) AS country,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'stores') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY updated_timestamp DESC) = 1
