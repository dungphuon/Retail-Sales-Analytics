# Retail Sales Analytics | End-to-End Data Analytics Project

![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-red)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)
![WPS Spreadsheet](https://img.shields.io/badge/WPS-Spreadsheet-green)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

## 1. Project Overview

This project demonstrates an end-to-end retail data analytics
workflow using the Sample Superstore dataset.

The project transforms raw transactional data into actionable
business insights through data cleaning, exploratory analysis,
SQL-based business analysis, dimensional modeling, interactive
Power BI dashboards, and strategic business recommendations.

## 2. Business Objectives

- Evaluate overall sales and profitability.
- Identify high-performing and underperforming products.
- Investigate the relationship between discounts and profitability.
- Analyze customer purchasing behavior and RFM segments.
- Evaluate regional performance and shipping efficiency.
- Identify sales trends and year-over-year growth.
- Develop actionable business recommendations.

## 3. Tools and Technologies

| Tool | Purpose |
|---|---|
| WPS Spreadsheet | Data exploration, pivot tables and reporting |
| SQL Server | Data cleaning, transformation and business analysis |
| SSMS | Database development and management |
| Power BI | Interactive dashboards and visualization |
| DAX | KPI calculations and time intelligence |
| GitHub | Project documentation and version control |

## 4. Dataset Overview

| Attribute | Value |
|---|---|
| Dataset | Sample Superstore |
| Order Period | 2014–2017 |
| Transaction Lines | 9,994 |
| Unique Orders | 5,009 |
| Unique Customers | 793 |
| Unique Product IDs | 1,862 |
| Product Categories | 3 |
| Regions | 4 |

The dataset contains retail transactions, including order dates,
customer information, product categories, geographical attributes,
sales, quantities, discounts, and profit.

## 5. Analytics Workflow

Raw Data
→ Data Quality Assessment
→ Data Cleaning
→ Exploratory Data Analysis
→ SQL Business Analysis
→ Dimensional Modeling
→ Power BI Visualization
→ Business Recommendations

## 6. Data Cleaning and Quality Assessment

The data preparation process included:

- Missing value assessment.
- Duplicate record detection.
- Data type validation.
- Date consistency checks.
- Numerical format standardization.
- Business rule validation.
- Data reconciliation across analytical layers.

Data quality checks were performed before and after transformation
to ensure consistency and reliability.

## 7. SQL Business Analysis

The SQL analysis covers:

- Sales and profitability KPIs.
- Product and sub-category performance.
- Discount impact analysis.
- Customer purchasing behavior.
- RFM customer segmentation.
- Regional and state-level performance.
- Shipping duration analysis.
- Monthly and annual sales trends.
- Year-over-year growth.

SQL techniques include joins, aggregations, CTEs, window functions,
CASE expressions, date functions, views, and indexes.

## 8. Data Modeling

A star schema was implemented to support analytical queries
and Power BI reporting.

### Fact Table

- FactSales

### Dimension Tables

- DimDate
- DimCustomer
- DimProduct
- DimGeography
- DimShipMode

The model uses surrogate keys and foreign key relationships
to support consistent analytical reporting.

Data reconciliation confirmed that the source, fact table,
and analytical view contained 9,994 transaction lines
with consistent sales and profit totals.

![Database Diagram](images/database_diagram.png)

## 9. Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Sales | $2,297,200.86 |
| Total Profit | $286,397.02 |
| Profit Margin | 12.47% |
| Total Orders | 5,009 |
| Total Customers | 793 |
| Total Quantity | 37,873 |
| Average Order Value | $458.61 |
| Repeat Customer Rate | 98.49% |
| 2017 Sales Growth | 20.36% |
| Loss-making Transaction Rate | 18.72% |

## 10. Power BI Dashboards

### 10.1 Executive Overview

Provides a high-level overview of sales, profitability,
customer activity, regional performance, and annual trends.

![Executive Overview](images/01_executive_overview.png)

### 10.2 Product Analysis

Evaluates product performance, sub-category profitability,
top-selling products, and discount impact.

![Product Analysis](images/02_product_analysis.png)

### 10.3 Customer Analysis

Analyzes customer purchasing behavior, repeat customers,
customer segments, and RFM segmentation.

![Customer Analysis](images/03_customer_analysis.png)

### 10.4 Regional Analysis

Identifies geographical differences in sales, profitability,
and regional business performance.

![Regional Analysis](images/04_regional_analysis.png)

### 10.5 Time Series Analysis

Analyzes monthly trends, year-over-year growth,
year-to-date sales, and rolling 12-month sales.

![Time Series Analysis](images/05_time_series_analysis.png)

## 11. Key Business Insights

### Profitability

- Technology achieved a profit margin of 17.40%.
- Furniture generated approximately $742K in sales
  but achieved a profit margin of only 2.49%.
- Approximately 18.72% of transaction lines generated losses.

### Discount Impact

- Transactions without discounts achieved a 29.51% profit margin.
- Discounts above 50% were associated with a profit margin
  of -119.20%.
- These findings indicate the need to review discount policies.

### Customer Analysis

- 781 out of 793 customers placed multiple orders
  during the historical analysis period.
- RFM analysis identified 104 Champions and 122 At Risk
  customers as of December 31, 2017.
- At Risk customers contributed approximately $552K
  in historical sales.

### Regional Performance

- West achieved the highest regional sales and profit margin.
- Central recorded the lowest regional profit margin at 7.92%.
- Texas generated approximately $25.73K in losses.

### Sales Trends

- Annual sales reached approximately $733K in 2017.
- Sales increased by 20.36% compared with 2016.
- November recorded the highest monthly sales in 2017.

## 12. Business Recommendations

| Recommendation | Proposed Target |
|---|---|
| Improve overall profitability | Profit margin of 14% |
| Review Furniture pricing and costs | Furniture margin of 5% |
| Improve Central regional performance | Central margin of 10% |
| Reduce loss-making transactions | Loss rate of 15% or lower |
| Improve Standard Class shipping | Orders shipped after 5 days at 25% or lower |

Additional recommendations include:

- Review excessive discount policies.
- Investigate underperforming products and markets.
- Develop targeted customer reactivation campaigns.
- Maintain engagement with high-value customers.
- Validate seasonal patterns before inventory planning.

The targets are proposed business objectives, not measured
improvements or validated forecasts.

## 13. Project Structure

- data/: Source dataset, subject to redistribution permissions.
- sql/: Database and analytical SQL scripts.
- reports/: Spreadsheet analysis and business recommendations.
- dashboard/: Power BI report.
- images/: Dashboard screenshots and database diagram.

## 14. How to Reproduce

1. Obtain the Sample Superstore dataset.
2. Create the database using the first SQL script.
3. Update the source file path in the import script.
4. Execute the SQL scripts in numerical order.
5. Open the Power BI report.
6. Update the SQL Server connection settings.
7. Refresh the data model.
8. Explore the dashboards using the available filters.

## 15. Limitations

- The analysis is based on historical sample data.
- Discount analysis identifies associations, not causality.
- RFM segmentation represents a fixed historical snapshot.
- Shipping duration is measured from Order Date to Ship Date,
  not actual delivery time.
- Proposed KPI targets have not been implemented or validated.

## 16. Skills Demonstrated

- Data Cleaning and Data Quality Assessment
- Exploratory Data Analysis
- SQL Query Development
- Dimensional Modeling
- Star Schema Design
- Business Intelligence
- DAX and Time Intelligence
- Customer Segmentation
- Data Visualization
- Business Communication

## 17. Conclusion

This project demonstrates the ability to transform raw retail
data into structured analytical models, interactive dashboards,
and actionable business recommendations.

The complete workflow highlights technical analytical skills
and business-oriented problem-solving.

## Author

Aspiring Data Analyst

- GitHub: YOUR_GITHUB_PROFILE
- LinkedIn: YOUR_LINKEDIN_PROFILE
