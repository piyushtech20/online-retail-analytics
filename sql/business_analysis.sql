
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


-- Business objective:-- Analyze monthly sales performance to identify high-revenue months, low-revenue months and the financial impact of cancellations.
-- What are the monthly gross and net sales trends?

-- Q2: Monthly Gross and Net Sales Trends

SELECT
    TO_CHAR(
        DATE_TRUNC('month', invoice_date),
        'YYYY-MM'
    ) AS sales_month,

    ROUND(SUM(CASE
        WHEN transaction_type = 'Sale'
        THEN revenue ELSE 0
    END), 2) AS gross_sales,

    ROUND(ABS(SUM(CASE
        WHEN transaction_type = 'Cancellation'
        THEN revenue ELSE 0
    END)), 2) AS cancellation_value,

    ROUND(SUM(revenue), 2) AS net_sales,

    COUNT(DISTINCT CASE
        WHEN transaction_type = 'Sale'
        THEN invoice_no
    END) AS total_orders

FROM retail_sales

GROUP BY DATE_TRUNC('month', invoice_date)

ORDER BY DATE_TRUNC('month', invoice_date);


-- Business objective:- Measure how much the company's revenue increases or decreases compared with the previous month.
-- What is the Month-over-Month (MoM) revenue growth rate?

-- Q3: Month-over-Month Revenue Growth

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', invoice_date) AS sales_month,
        SUM(revenue) AS monthly_revenue
    FROM retail_sales
    WHERE transaction_type = 'Sale'
    GROUP BY 1
),

previous_sales AS (
    SELECT
        sales_month,
        monthly_revenue,

        LAG(monthly_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_sales
)

SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS sales_month,

    ROUND(monthly_revenue, 2) AS monthly_revenue,

    ROUND(previous_month_revenue, 2)
        AS previous_month_revenue,

    ROUND(
        monthly_revenue - previous_month_revenue, 2
    ) AS revenue_change,

    ROUND(
        (monthly_revenue - previous_month_revenue)
        * 100 / NULLIF(previous_month_revenue, 0),
        2
    ) AS mom_growth_pct

FROM previous_sales

ORDER BY previous_sales.sales_month;


-- Which days and hours generate the highest sales and order volume?
-- Business objective: Identify the busiest days and hours to help the business optimize staffing, promotional campaigns, inventory availability and order processing.

-- Q4: Peak Sales Days and Hours

SELECT
    'Day' AS analysis_type,
    TO_CHAR(invoice_date, 'FMDay') AS sales_period,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS gross_sales,
    ROUND(
        SUM(revenue) / COUNT(DISTINCT invoice_no), 2
    ) AS average_order_value
FROM retail_sales
WHERE transaction_type = 'Sale'
GROUP BY sales_period

UNION ALL

SELECT
    'Hour' AS analysis_type,
    TO_CHAR(invoice_date, 'HH24:00') AS sales_period,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS gross_sales,
    ROUND(
        SUM(revenue) / COUNT(DISTINCT invoice_no), 2
    ) AS average_order_value
FROM retail_sales
WHERE transaction_type = 'Sale'
GROUP BY sales_period

ORDER BY analysis_type, gross_sales DESC;


-- What are the top 10 products by revenue?
-- Business objective: Identify the products that contribute the most revenue to the business.

-- Q5: Top 10 Products by Revenue

SELECT
    stock_code,
    MAX(description) AS product_name,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS gross_sales

FROM retail_sales

WHERE transaction_type = 'Sale'

GROUP BY stock_code

ORDER BY gross_sales DESC, stock_code

LIMIT 10;



-- What are the top 10 products by quantity sold?
-- Business objective: Identify the products with the highest sales volume to understand product demand and support inventory planning, purchasing decisions and stock management.

-- Q6: Top 10 Products by Quantity Sold

SELECT
    stock_code,
    MAX(description) AS product_name,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS gross_sales,
    ROUND(
        SUM(revenue) / NULLIF(SUM(quantity), 0), 2
    ) AS average_selling_price

FROM retail_sales

WHERE transaction_type = 'Sale'

GROUP BY stock_code

ORDER BY units_sold DESC, stock_code

LIMIT 10;



-- Which 10 products generate the lowest positive revenue?
-- Business objective: Identify low-revenue products to help management review product performance, inventory allocation, pricing and promotional strategies.

-- Q7: Bottom 10 Products by Revenue

SELECT
    stock_code,
    MAX(description) AS product_name,
    SUM(quantity) AS units_sold,
    COUNT(DISTINCT invoice_no) AS total_orders,
    ROUND(SUM(revenue), 2) AS gross_sales

FROM retail_sales

WHERE transaction_type = 'Sale'

GROUP BY stock_code

HAVING SUM(revenue) > 0

ORDER BY gross_sales ASC, stock_code

LIMIT 10;



-- Which countries generate the highest revenue?
-- Business objective: Perform geographical sales analysis to identify the most valuable markets for the business.

-- Q8: Country-wise Sales Performance

SELECT
    country,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity) AS units_sold,
    ROUND(SUM(revenue), 2) AS gross_sales,
    ROUND(
        SUM(revenue) / NULLIF(COUNT(DISTINCT invoice_no), 0), 2
    ) AS average_order_value

FROM retail_sales

WHERE transaction_type = 'Sale'

GROUP BY country

ORDER BY gross_sales DESC, country;


-- What percentage of total revenue does each country contribute?
-- Business objective: Identify how much each country contributes to overall business revenue.

-- Q9: Revenue Contribution Using CTE

WITH country_sales AS (
    SELECT
        country,
        SUM(revenue) AS gross_sales
    FROM retail_sales
    WHERE transaction_type = 'Sale'
    GROUP BY country
)

SELECT
    country,
    ROUND(gross_sales, 2) AS gross_sales,

    ROUND(
        gross_sales * 100 /
        NULLIF(
            (SELECT SUM(gross_sales) FROM country_sales),
            0
        ), 2
    ) AS revenue_contribution_pct

FROM country_sales

ORDER BY revenue_contribution_pct DESC, country;



-- Who are the top 10 customers by total purchase value?
-- Business objective: Identify the most valuable customers based on their total spending.

-- Q10: Top 10 Customers by Purchase Value

SELECT
    customer_id,
    COUNT(DISTINCT invoice_no) AS total_orders,
    SUM(quantity) AS units_purchased,
    ROUND(SUM(revenue), 2) AS total_spending,
    ROUND(
        SUM(revenue) / NULLIF(COUNT(DISTINCT invoice_no), 0), 2
    ) AS average_order_value

FROM retail_sales

WHERE transaction_type = 'Sale'
AND customer_id IS NOT NULL

GROUP BY customer_id

ORDER BY total_spending DESC, customer_id

LIMIT 10;


-- How many customers are one-time purchasers versus repeat purchasers?
-- Business objective: Segment customers based on their purchasing behaviour to understand customer loyalty, repeat purchasing patterns and retention opportunities.

-- Q11: One-Time vs Repeat Customers

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_no) AS total_orders,
        SUM(revenue) AS total_spending

    FROM retail_sales

    WHERE transaction_type = 'Sale'
    AND customer_id IS NOT NULL

    GROUP BY customer_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-Time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers,
    SUM(total_orders) AS total_orders,
    ROUND(SUM(total_spending), 2) AS gross_sales,
    ROUND(AVG(total_spending), 2) AS avg_customer_spending

FROM customer_orders

GROUP BY customer_type

ORDER BY total_customers DESC;



-- What is the repeat customer rate of the business?
-- Business objective: Calculate the percentage of customers who have purchased more than once.

-- Q12: Repeat Customer Rate

WITH customer_orders AS (
    SELECT
        customer_id,
        COUNT(DISTINCT invoice_no) AS total_orders

    FROM retail_sales

    WHERE transaction_type = 'Sale'
    AND customer_id IS NOT NULL

    GROUP BY customer_id
)

SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN total_orders = 1 THEN 1
        ELSE 0
    END) AS one_time_customers,

    SUM(CASE
        WHEN total_orders >= 2 THEN 1
        ELSE 0
    END) AS repeat_customers,

    ROUND(
        SUM(CASE
            WHEN total_orders >= 2 THEN 1
            ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS repeat_customer_rate,

    ROUND(
        SUM(CASE
            WHEN total_orders = 1 THEN 1
            ELSE 0
        END) * 100.0 / NULLIF(COUNT(*), 0), 2
    ) AS one_time_customer_rate

FROM customer_orders;



-- What are the top three revenue-generating products in each country?
-- Business objective: Identify the most popular products by revenue within each geographical market.

-- Q13: Top 3 Products by Revenue in Each Country

WITH product_sales AS (
    SELECT
        country,
        stock_code,
        MAX(description) AS product_name,
        SUM(quantity) AS units_sold,
        SUM(revenue) AS gross_sales

    FROM retail_sales

    WHERE transaction_type = 'Sale'

    GROUP BY country, stock_code
),

ranked_products AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY country
            ORDER BY gross_sales DESC
        ) AS product_rank

    FROM product_sales
)

SELECT
    country,
    stock_code,
    product_name,
    units_sold,
    ROUND(gross_sales, 2) AS gross_sales,
    product_rank

FROM ranked_products

WHERE product_rank <= 3

ORDER BY country, product_rank, stock_code;



-- What are the monthly cancellation values and cancellation rates?
-- Business objective: Analyze monthly cancellations to understand their financial impact on the business.

-- Q14: Monthly Cancellation Analysis

WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', invoice_date) AS sales_month,

        SUM(CASE
            WHEN transaction_type = 'Sale'
            THEN revenue ELSE 0
        END) AS gross_sales,

        ABS(SUM(CASE
            WHEN transaction_type = 'Cancellation'
            THEN revenue ELSE 0
        END)) AS cancellation_value,

        SUM(revenue) AS net_sales

    FROM retail_sales

    GROUP BY DATE_TRUNC('month', invoice_date)
)

SELECT
    TO_CHAR(sales_month, 'YYYY-MM') AS sales_month,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(cancellation_value, 2) AS cancellation_value,
    ROUND(net_sales, 2) AS net_sales,

    ROUND(
        cancellation_value * 100.0 /
        NULLIF(gross_sales, 0), 2
    ) AS cancellation_value_rate

FROM monthly_sales

ORDER BY monthly_sales.sales_month;



-- Which products have the highest cancellation value and cancellation value rate?
-- Business objective: Identify products that generate the highest financial impact through cancellations.

-- Q15: Top 10 Products by Cancellation Value

WITH product_sales AS (
    SELECT
        stock_code,
        MAX(description) AS product_name,

        SUM(CASE
            WHEN transaction_type = 'Sale'
            THEN quantity ELSE 0
        END) AS units_sold,

        ABS(SUM(CASE
            WHEN transaction_type = 'Cancellation'
            THEN quantity ELSE 0
        END)) AS cancelled_units,

        SUM(CASE
            WHEN transaction_type = 'Sale'
            THEN revenue ELSE 0
        END) AS gross_sales,

        ABS(SUM(CASE
            WHEN transaction_type = 'Cancellation'
            THEN revenue ELSE 0
        END)) AS cancellation_value,

        SUM(revenue) AS net_sales

    FROM retail_sales

    GROUP BY stock_code
)

SELECT
    stock_code,
    product_name,
    units_sold,
    cancelled_units,
    ROUND(gross_sales, 2) AS gross_sales,
    ROUND(cancellation_value, 2) AS cancellation_value,
    ROUND(net_sales, 2) AS net_sales,

    ROUND(
        cancellation_value * 100.0 /
        NULLIF(gross_sales, 0), 2
    ) AS cancellation_value_rate

FROM product_sales

WHERE cancellation_value > 0

ORDER BY cancellation_value DESC, stock_code

LIMIT 10;



-- Business question: How can we evaluate customer purchasing behaviour based on how recently, how frequently and how much each customer purchases?
-- Q16: Calculate RFM metrics for each customer

WITH reference_date AS (
    SELECT
        MAX(invoice_date)::DATE + 1 AS ref_date
    FROM retail_sales
    WHERE transaction_type = 'Sale'
)

SELECT
    customer_id,

    MAX(invoice_date)::DATE AS last_purchase_date,

    (SELECT ref_date FROM reference_date)
        - MAX(invoice_date)::DATE AS recency,

    COUNT(DISTINCT invoice_no) AS frequency,

    ROUND(SUM(revenue), 2) AS monetary

FROM retail_sales

WHERE transaction_type = 'Sale'
    AND customer_id IS NOT NULL

GROUP BY customer_id

ORDER BY customer_id;


-- Business question: How can we rank customers based on their purchasing behaviour and identify their relative value to the business?

-- Q17: Assign RFM scores to customers

WITH rfm AS (
    SELECT
        customer_id,

        (
            SELECT MAX(invoice_date)::DATE + 1
            FROM retail_sales
            WHERE transaction_type = 'Sale'
        ) - MAX(invoice_date)::DATE AS recency,

        COUNT(DISTINCT invoice_no) AS frequency,

        SUM(revenue) AS monetary

    FROM retail_sales
    WHERE transaction_type = 'Sale'
        AND customer_id IS NOT NULL

    GROUP BY customer_id
),

rfm_scores AS (
    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY recency DESC, customer_id
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC, customer_id
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC, customer_id
        ) AS m_score

    FROM rfm
)

SELECT
    customer_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,
    r_score,
    f_score,
    m_score,

    CONCAT(r_score, f_score, m_score) AS rfm_score,

    r_score + f_score + m_score AS total_score

FROM rfm_scores

ORDER BY total_score DESC, customer_id;



-- Business question: How can we segment customers based on their purchasing behaviour to improve customer engagement, retention and revenue?

-- Q18: Segment customers using RFM scores

CREATE OR REPLACE VIEW customer_rfm AS

WITH rfm AS (
    SELECT
        customer_id,

        (
            SELECT MAX(invoice_date)::DATE + 1
            FROM retail_sales
            WHERE transaction_type = 'Sale'
        ) - MAX(invoice_date)::DATE AS recency,

        COUNT(DISTINCT invoice_no) AS frequency,

        SUM(revenue) AS monetary

    FROM retail_sales

    WHERE transaction_type = 'Sale'
        AND customer_id IS NOT NULL

    GROUP BY customer_id
),

rfm_scores AS (
    SELECT
        *,

        NTILE(5) OVER (
            ORDER BY recency DESC, customer_id
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC, customer_id
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC, customer_id
        ) AS m_score

    FROM rfm
)

SELECT
    customer_id,
    recency,
    frequency,
    ROUND(monetary, 2) AS monetary,
    r_score,
    f_score,
    m_score,

    CONCAT(r_score, f_score, m_score) AS rfm_score,

    r_score + f_score + m_score AS total_score,

    CASE
        WHEN r_score >= 4
            AND f_score >= 4
            AND m_score >= 4
            THEN 'Champions'

        WHEN r_score >= 3
            AND f_score >= 4
            THEN 'Loyal Customers'

        WHEN r_score >= 4
            AND frequency >= 2
            THEN 'Potential Loyalists'

        WHEN r_score >= 4
            AND frequency = 1
            THEN 'Recent Customers'

        WHEN r_score <= 2
            AND (f_score >= 3 OR m_score >= 4)
            THEN 'At-Risk Customers'

        WHEN r_score <= 2
            THEN 'Inactive Customers'

        ELSE 'Need Attention'

    END AS customer_segment

FROM rfm_scores;

SELECT * FROM customer_rfm
LIMIT 10;

SELECT *
FROM customer_rfm
ORDER BY total_score DESC, customer_id
LIMIT 10;

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT customer_id) AS unique_customers
FROM customer_rfm;

SELECT DISTINCT customer_segment
FROM customer_rfm;

SELECT *
FROM customer_rfm
WHERE customer_id IS NULL
    OR customer_segment IS NULL
    OR recency < 1
    OR frequency < 1
    OR monetary <= 0;


-- Business question: Which customer segments contribute the most revenue, and how does purchasing behaviour differ across segments?

-- Q19: Analyze customer segment performance

SELECT
    customer_segment,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        NULLIF(
            (SELECT COUNT(*) FROM customer_rfm), 0
        ),
        2
    ) AS customer_contribution_pct,

    ROUND(SUM(monetary), 2) AS total_revenue,

    ROUND(
        SUM(monetary) * 100.0 /
        NULLIF(
            (SELECT SUM(monetary) FROM customer_rfm), 0
        ),
        2
    ) AS revenue_contribution_pct,

    ROUND(AVG(monetary), 2) AS avg_customer_spending,

    ROUND(AVG(recency), 2) AS avg_recency,

    ROUND(AVG(frequency), 2) AS avg_frequency

FROM customer_rfm

GROUP BY customer_segment

ORDER BY total_revenue DESC;



-- Business question: Which high-value customers are potentially at risk of becoming inactive, and how much historical revenue do they represent?

-- Q20: Identify high-value at-risk customers

SELECT
    customer_id,
    recency,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    rfm_score,
    customer_segment

FROM customer_rfm

WHERE customer_segment = 'At-Risk Customers'
    AND f_score >= 4
    AND m_score >= 4

ORDER BY monetary DESC, customer_id

LIMIT 10;



