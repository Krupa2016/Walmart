{{ config(unique_key='customer_id') }}

SELECT
    customer_id,
    INITCAP(TRIM(first_name)) AS first_name,
    INITCAP(TRIM(last_name)) AS last_name,
    LOWER(TRIM(email)) AS email,
    TRIM(phone) AS phone,
    INITCAP(TRIM(city)) AS city,
    UPPER(TRIM(province)) AS province,
    UPPER(TRIM(country)) AS country,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'customers') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY updated_timestamp DESC) = 1
