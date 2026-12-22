WITH customer_orders AS (
    SELECT
        customer_id,
        MAX(customer_first_name) AS first_name,
        MAX(customer_last_name) AS last_name,
        MAX(customer_email) AS email,
        MAX(customer_province) AS province,
        MAX(order_date) AS last_order_date,
        DATE_DIFF(CURRENT_DATE(), MAX(order_date), DAY) AS recency_days,
        COUNT(DISTINCT order_id) AS frequency_orders,
        ROUND(SUM(line_amount), 2) AS monetary_spend
    FROM {{ ref('obt_b') }}
    WHERE order_status = 'COMPLETED'
      AND customer_id IS NOT NULL
    GROUP BY 1
)
SELECT
    *,
    CASE
        WHEN recency_days <= 30 AND frequency_orders >= 5 THEN 'VIP'
        WHEN recency_days <= 60 AND frequency_orders >= 2 THEN 'Loyal'
        WHEN recency_days <= 90 THEN 'Promising'
        WHEN recency_days > 90 AND frequency_orders >= 2 THEN 'At-Risk'
        ELSE 'Inactive / One-Time'
    END AS customer_segment
FROM customer_orders
