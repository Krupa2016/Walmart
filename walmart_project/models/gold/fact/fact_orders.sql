SELECT
    order_id,
    order_item_id,
    product_id,
    store_id,
    customer_id,
    order_date,
    order_hour,
    order_status,
    payment_method,
    total_amount,
    quantity,
    unit_price,
    line_amount,
    price_variance,
    is_discounted
FROM {{ ref('obt_b') }}
