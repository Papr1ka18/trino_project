CREATE TABLE planning.monthly_order_plan (
    month_start date PRIMARY KEY,
    planned_orders int NOT NULL,
    CONSTRAINT month_starts_on_first_day CHECK (DAYOFMONTH(month_start) = 1),
    CONSTRAINT positive_order_plan CHECK (planned_orders > 0)
);
