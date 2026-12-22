{{ config(unique_key='customer_id') }}

SELECT *, current_timestamp() AS processed_at
FROM {{ source('walmart', 'customers') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}