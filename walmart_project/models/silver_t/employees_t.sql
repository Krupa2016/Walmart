{{ config(unique_key='employee_id') }}

SELECT
    employee_id,
    store_id,
    INITCAP(TRIM(first_name)) AS first_name,
    INITCAP(TRIM(last_name)) AS last_name,
    LOWER(TRIM(email)) AS email,
    INITCAP(TRIM(job_title)) AS job_title,
    salary,
    created_timestamp,
    updated_timestamp,
    SAFE_CAST(is_active AS BOOL) AS is_active,
    CURRENT_TIMESTAMP() AS processed_at
FROM {{ source('walmart', 'employees') }}
{% if is_incremental() %}
WHERE updated_timestamp > (SELECT MAX(updated_timestamp) FROM {{ this }})
{% endif %}
QUALIFY ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY updated_timestamp DESC) = 1
