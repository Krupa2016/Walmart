{{ config(unique_key='order_id') }}

SELECT *, current_timestamp() AS processed_at
FROM {{ source('walmart', 'orders') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}