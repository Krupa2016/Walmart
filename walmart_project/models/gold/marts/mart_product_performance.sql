WITH product_stats AS (
    SELECT
        product_id,
        product_name,
        category,
        brand,
        catalog_price,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity) AS total_units_sold,
        ROUND(SUM(line_amount), 2) AS gross_revenue,
        ROUND(SUM(price_variance), 2) AS total_discount_given,
        COUNTIF(is_discounted) AS discounted_line_items
    FROM {{ ref('obt_b') }}
    WHERE order_status = 'COMPLETED'
    GROUP BY 1, 2, 3, 4, 5
)
SELECT
    *,
    ROUND(
        SAFE_DIVIDE(gross_revenue, SUM(gross_revenue) OVER (PARTITION BY category)) * 100,
        2
    ) AS category_revenue_share_pct
FROM product_stats
