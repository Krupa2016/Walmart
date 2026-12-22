{{ config(unique_key='order_item_id') }}

SELECT
    order_item_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    line_amount,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'order_items') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY order_item_id ORDER BY updated_timestamp DESC) = 1
