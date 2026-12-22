{{ config(unique_key='product_id') }}

SELECT
    product_id,
    TRIM(product_name) AS product_name,
    INITCAP(TRIM(category)) AS category,
    TRIM(brand) AS brand,
    price,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'products') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY updated_timestamp DESC) = 1
