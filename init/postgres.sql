CREATE TABLE public.orders (
    order_id text PRIMARY KEY,
    customer_id text NOT NULL,
    order_status text NOT NULL,
    order_purchase_timestamp timestamp NOT NULL,
    order_approved_at timestamp,
    order_delivered_carrier_date timestamp,
    order_delivered_customer_date timestamp,
    order_estimated_delivery_date timestamp NOT NULL
);

COPY public.orders FROM '/seed/orders.csv' WITH (
    FORMAT csv,
    HEADER true,
    DELIMITER E'\t',
    NULL 'NULL',
    FORCE_NULL (
        order_approved_at,
        order_delivered_carrier_date,
        order_delivered_customer_date
    )
);

ANALYZE public.orders;
