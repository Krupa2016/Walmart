{{ config(unique_key='order_id') }}

SELECT
    order_id,
    customer_id,
    store_id,
    order_timestamp,
    UPPER(TRIM(payment_method)) AS payment_method,
    UPPER(TRIM(order_status)) AS order_status,
    total_amount,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'orders') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_timestamp DESC) = 1
