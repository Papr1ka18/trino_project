-- Count delivered orders by the month they were placed.
WITH actual_by_month AS (
    SELECT
        CAST(date_trunc('month', order_purchase_timestamp) AS date) AS month_start,
        count(*) AS actual_orders
    FROM pg.public.orders
    WHERE order_status = 'delivered'
    GROUP BY 1
)
SELECT
    plan.month_start,
    plan.planned_orders,
    coalesce(actual.actual_orders, 0) AS actual_orders,
    CAST(round(100.000000000000 * coalesce(actual.actual_orders, 0) / plan.planned_orders, 2)
        AS decimal(23, 2)) AS fulfillment_pct,
    CASE
        WHEN coalesce(actual.actual_orders, 0) >= plan.planned_orders THEN 'met'
        ELSE 'not_met'
    END AS status
FROM mysql.planning.monthly_order_plan AS plan
LEFT JOIN actual_by_month AS actual ON plan.month_start = actual.month_start
ORDER BY plan.month_start;
