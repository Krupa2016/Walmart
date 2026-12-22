SELECT
    order_date,
    store_id,
    store_name,
    store_city,
    store_province,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'COMPLETED' THEN order_id END) AS completed_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'PENDING' THEN order_id END) AS pending_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'RETURNED' THEN order_id END) AS returned_orders,
    COUNT(DISTINCT CASE WHEN order_status = 'CANCELLED' THEN order_id END) AS cancelled_orders,
    SUM(CASE WHEN order_status = 'COMPLETED' THEN quantity ELSE 0 END) AS units_sold,
    ROUND(SUM(CASE WHEN order_status = 'COMPLETED' THEN line_amount ELSE 0 END), 2) AS net_revenue,
    ROUND(
        SAFE_DIVIDE(
            SUM(CASE WHEN order_status = 'COMPLETED' THEN line_amount ELSE 0 END),
            COUNT(DISTINCT CASE WHEN order_status = 'COMPLETED' THEN order_id END)
        ),
        2
    ) AS avg_order_value
FROM {{ ref('obt_b') }}
GROUP BY 1, 2, 3, 4, 5
