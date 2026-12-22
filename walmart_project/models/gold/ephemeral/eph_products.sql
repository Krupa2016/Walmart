SELECT DISTINCT
    product_id,
    product_name,
    category,
    brand,
    catalog_price AS price,
    product_created_timestamp,
    product_updated_timestamp
FROM {{ ref('obt_b') }}
WHERE product_id IS NOT NULL
