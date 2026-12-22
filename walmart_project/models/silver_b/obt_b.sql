SELECT
    -- Order fields
    o.order_id,
    o.store_id,
    o.order_timestamp,
    DATE(o.order_timestamp) AS order_date,
    EXTRACT(HOUR FROM o.order_timestamp) AS order_hour,
    o.payment_method,
    o.order_status,
    o.total_amount,
    o.created_timestamp AS order_created_timestamp,
    o.updated_timestamp AS order_updated_timestamp,
    o.is_active AS order_is_active,

    -- Order item fields & pricing metrics
    oi.order_item_id,
    oi.quantity,
    oi.unit_price,
    oi.line_amount,
    ROUND(oi.line_amount - (oi.quantity * p.price), 2) AS price_variance,
    (oi.unit_price < p.price) AS is_discounted,

    -- Customer fields
    c.customer_id,
    c.first_name AS customer_first_name,
    c.last_name AS customer_last_name,
    c.email AS customer_email,
    c.city AS customer_city,
    c.province AS customer_province,
    c.created_timestamp AS customer_created_timestamp,
    c.updated_timestamp AS customer_updated_timestamp,

    -- Product fields
    p.product_id,
    p.product_name,
    p.category,
    p.brand,
    p.price AS catalog_price,
    p.created_timestamp AS product_created_timestamp,
    p.updated_timestamp AS product_updated_timestamp,

    -- Store fields
    s.store_name,
    s.city AS store_city,
    s.province AS store_province,
    s.created_timestamp AS store_created_timestamp,
    s.updated_timestamp AS store_updated_timestamp

FROM {{ ref('orders_t') }} o
LEFT JOIN {{ ref('order_items_t') }} oi ON o.order_id = oi.order_id
LEFT JOIN {{ ref('customers_t') }} c ON o.customer_id = c.customer_id
LEFT JOIN {{ ref('products_t') }} p ON oi.product_id = p.product_id
LEFT JOIN {{ ref('stores_t') }} s ON o.store_id = s.store_id
