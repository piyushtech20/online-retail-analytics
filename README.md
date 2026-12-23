# Online Retail Analytics | End-to-End Data Analysis Project

## Project Overview

This project analyses the transactional data of a UK-based online retail business to understand sales performance, customer purchasing behaviour, cancellation impact and customer segmentation.

The analysis follows an end-to-end data analytics workflow using Python for data preparation, PostgreSQL for business analysis and Power BI for interactive reporting.

## Business Objectives

- Analyse overall sales and monthly revenue trends.
- Identify top-performing products and international markets.
- Measure repeat customer behaviour.
- Evaluate the financial impact of cancellations.
- Segment customers using RFM analysis.
- Provide actionable business recommendations.

## Tools and Technologies

| Tool | Purpose |
|---|---|
| Python | Data preparation and cleaning |
| Pandas | Data manipulation and exploratory analysis |
| NumPy | Data transformation and calculations |
| PostgreSQL | Business queries and RFM analysis |
| Power BI | Data modelling and interactive dashboards |
| DAX | KPI measures and business calculations |
| GitHub | Project documentation |

## Dataset

The analysis covers online retail transactions from 1 December 2010 to 9 December 2011.

The dataset includes:

- Invoice Number
- Stock Code
- Product Description
- Quantity
- Invoice Date
- Unit Price
- Customer ID
- Country

Original dataset reference: [UCI Online Retail Dataset](https://archive.ics.uci.edu/dataset/352/online-retail)

## Project Workflow

1. Data understanding
2. Data cleaning with Python
3. Feature engineering and transaction classification
4. Exploratory data analysis
5. Data import into PostgreSQL
6. SQL business analysis
7. RFM customer segmentation
8. Power BI data modelling and dashboard development
9. Business insights and recommendations

## Data Cleaning and Transformation

- Examined missing values and duplicate records.
- Standardised column names and data types.
- Converted invoice dates into datetime format.
- Classified product descriptions and non-product transactions using flags.
- Identified sales and cancellation transactions.
- Calculated transaction-level revenue.
- Prepared a cleaned dataset for SQL and Power BI.

## SQL Analysis

Business questions were solved using PostgreSQL to analyse:

- Revenue and order performance
- Monthly sales trends
- Top-performing products
- Country-wise sales
- Customer purchasing behaviour
- Repeat and one-time customers
- Cancellation impact
- RFM customer segments

SQL concepts used include aggregate functions, GROUP BY, CASE statements, CTEs and window functions.

## Key Performance Indicators

| Metric | Value |
|---|---:|
| Gross Sales | £10.25M |
| Net Sales | £9.77M |
| Total Orders | 19,773 |
| Total Purchasing Customers | 4,334 |
| Gross Average Order Value | £518.24 |
| Repeat Customer Rate | 65.27% |
| Cancellation Value | £475.90K |
| Cancellation Value Rate | 4.64% |

## Power BI Dashboards

### 1. Executive Sales Overview

Displays overall revenue, orders, monthly sales trends, international markets, top-performing products and month-on-month growth.

![Executive Sales Overview](screenshots/executive_sales_overview.png)

### 2. Customer and Cancellation Analysis

Analyses customer retention, repeat purchases, cancellation trends and customers and products ranked by sales or cancellation value.

![Customer and Cancellation Analysis](screenshots/customer_cancellation.png)

### 3. RFM Customer Segmentation

Segments customers based on:

- Recency - Days since the last purchase
- Frequency - Number of distinct purchase orders
- Monetary - Total purchase value

The dashboard compares customer distribution, purchase frequency, recency and monetary contribution across customer segments.

![RFM Customer Segmentation](screenshots/rfm_segmentation.png)

### 4. Business Insights and Recommendations

Summarises the analytical findings and recommended business actions.

![Business Insights](screenshots/business_insights.png)

## Key Business Insights

- The United Kingdom was the highest revenue-generating market.
- November 2011 recorded the highest monthly sales.
- 65.27% of purchasing customers placed multiple orders.
- 34.73% of purchasing customers placed only one order.
- Cancellations represented 4.64% of gross sales value.
- Champions were high-value customers with strong purchasing frequency among the segments reviewed.

## Business Recommendations

- Introduce second-purchase incentives to improve customer retention.
- Develop loyalty benefits for high-value customers.
- Launch targeted win-back campaigns for at-risk and inactive customers.
- Investigate high-value cancellations and order fulfilment issues.
- Plan inventory and campaigns before peak demand periods.
- Evaluate growth opportunities in international markets.

## Project Limitations

- December 2011 contains partial-month data through 9 December.
- Missing customer IDs limit customer-level analysis.
- The dataset does not provide confirmed cancellation reasons.
- RFM segments represent purchasing behaviour during a fixed historical analysis period.
- Business recommendations require further testing to measure their impact.

## How to Run the Project

1. Obtain the original dataset from the referenced source.
2. Update the dataset path in the Python notebook.
3. Run the data cleaning and transformation steps.
4. Import the cleaned dataset into PostgreSQL.
5. Execute the business analysis and RFM SQL scripts.
6. Open the Power BI report and update the data source connections if required.

## Conclusion

This project demonstrates how raw transactional data can be transformed into meaningful business insights using Python, SQL and Power BI.

The analysis identifies opportunities to improve customer retention, understand revenue losses and support data-driven marketing decisions.

## Author

Piyush Rathore

Aspiring Data Analyst | Python | SQL | Power BI | Excel

## Dataset Attribution

Chen, D. (2015). Online Retail [Dataset].
UCI Machine Learning Repository.
https://doi.org/10.24432/C5BW33

The referenced UCI dataset is licensed under CC BY 4.0.
