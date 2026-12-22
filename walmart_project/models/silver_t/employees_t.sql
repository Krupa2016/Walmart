{{ config(unique_key='employee_id') }}

SELECT *, current_timestamp() AS processed_at
FROM {{ source('walmart', 'employees') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}