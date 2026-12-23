
CREATE TABLE retail_sales (
    invoice_no VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INT,
    invoice_date TIMESTAMP,
    unit_price NUMERIC(12,4),
    customer_id INT,
    country VARCHAR(100),
    revenue NUMERIC(18,4),
    transaction_type VARCHAR(20)
);




-- Understand the overall financial and operational performance of the online retail company.

-- Q1: Overall Business KPIs

WITH kpi AS (
    SELECT
        SUM(CASE
            WHEN transaction_type = 'Sale'
            THEN revenue ELSE 0
        END) AS gross_sales,

        ABS(SUM(CASE
            WHEN transaction_type = 'Cancellation'
            THEN revenue ELSE 0
        END)) AS cancellation_value,

        SUM(revenue) AS net_sales,

        COUNT(DISTINCT CASE
            WHEN transaction_type = 'Sale'
            THEN invoice_no
        END) AS total_orders,

        COUNT(DISTINCT CASE
            WHEN transaction_type = 'Sale'
            THEN customer_id
        END) AS total_customers,

        COUNT(DISTINCT CASE
            WHEN transaction_type = 'Sale'
            THEN stock_code
        END) AS total_products,

        SUM(CASE
            WHEN transaction_type = 'Sale'
            THEN quantity ELSE 0
        END) AS units_sold

    FROM retail_sales
)

SELECT
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(cancellation_value, 2) AS cancellation_value,
    ROUND(net_sales, 2) AS net_sales,
    total_orders,
    total_customers,
    total_products,
    units_sold,

    ROUND(
        gross_sales / NULLIF(total_orders, 0), 2
    ) AS average_order_value,

    ROUND(
        cancellation_value * 100 /
        NULLIF(gross_sales, 0), 2
    ) AS cancellation_value_rate

FROM kpi;



