# Retail Sales Analytics | End-to-End Data Analytics Project

![SQL Server](https://img.shields.io/badge/SQL%20Server-Database-red)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)
![WPS](https://img.shields.io/badge/WPS-Spreadsheet-green)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

## 1. Project Overview

An end-to-end retail analytics project using the Sample Superstore dataset to evaluate sales performance, profitability, customer behavior, and business growth.

The project covers data cleaning, exploratory data analysis, SQL business analysis, dimensional modeling, interactive Power BI dashboards, and actionable business recommendations.

## 2. Dataset & Tools

- **Dataset:** Sample Superstore (2014–2017)
- **Transaction Lines:** 9,994
- **Orders:** 5,009
- **Customers:** 793
- **Unique Product IDs:** 1,862

| Tool | Application |
|---|---|
| WPS Spreadsheet | Data exploration, pivot tables, business insights |
| SQL Server | Data cleaning, transformation, business analysis |
| Power BI & DAX | Interactive dashboards, KPIs, time intelligence |
| Git & GitHub | Version control and project documentation |

## 3. Analytics Workflow

1. Data Collection & Quality Assessment
2. Data Cleaning & Exploratory Analysis
3. SQL Business Analysis
4. Dimensional Modeling (Star Schema)
5. Power BI Dashboard Development
6. Business Insights & Recommendations

## 4. Data Modeling

Designed a star schema consisting of one fact table and five dimension tables:

- **Fact:** FactSales
- **Dimensions:** DimDate, DimCustomer, DimProduct, DimGeography, DimShipMode

Validated data consistency across the source, fact table, and analytical view.

![Star Schema](images/database_diagram.png)

## 5. Key Performance Indicators

| KPI | Result |
|---|---:|
| Total Sales | $2,297,200.86 |
| Total Profit | $286,397.02 |
| Profit Margin | 12.47% |
| Total Orders | 5,009 |
| Total Customers | 793 |
| Average Order Value | $458.61 |
| Repeat Customer Rate | 98.49% |
| 2017 YoY Sales Growth | +20.36% |

## 6. Power BI Dashboards

### Executive Overview
Overall business performance, profitability, and sales trends.

![Executive Overview](images/01_executive_overview.png)

### Product Analysis
Product performance, sub-category profitability, and discount impact.

![Product Analysis](images/02_product_analysis.png)

### Customer Analysis
Customer behavior, purchasing patterns, and RFM segmentation.

![Customer Analysis](images/03_customer_analysis.png)

### Regional Analysis
Regional sales, profitability, and geographical performance.

![Regional Analysis](images/04_regional_analysis.png)

### Time Series Analysis
Monthly trends, YoY growth, YTD sales, and rolling 12-month sales.

![Time Series Analysis](images/05_time_series_analysis.png)

## 7. Key Business Insights

- **Profitability:** Furniture generated approximately $742K in sales but achieved a profit margin of only 2.49%.
- **Discount Impact:** Discounts above 50% were associated with a negative profit margin of -119.20%.
- **Customer Segmentation:** RFM analysis identified 104 Champions and 122 At Risk customers as of December 31, 2017.
- **Regional Performance:** Central recorded the lowest regional profit margin (7.92%), while Texas generated a loss of $25.73K.
- **Sales Growth:** Annual sales reached $733.22K in 2017, increasing by 20.36% compared with 2016.
- **Transaction Profitability:** 18.72% of transaction lines generated losses.

## 8. Business Recommendations

| Business Area | Current | Proposed Target |
|---|---:|---:|
| Overall Profit Margin | 12.47% | 14.00% |
| Furniture Profit Margin | 2.49% | 5.00% |
| Central Profit Margin | 7.92% | 10.00% |
| Loss-making Transaction Rate | 18.72% | ≤ 15.00% |

Recommended actions include optimizing discount policies, reviewing underperforming products, improving regional profitability, and developing targeted customer retention campaigns.

*Targets are proposed objectives, not achieved results. Findings are based on historical sample data and do not establish causality.*

## 9. Repository Structure

    Retail-Sales-Analytics/
    ├── data/         # Source data
    ├── sql/          # 10 SQL scripts
    ├── reports/      # Spreadsheet analysis and recommendations
    ├── dashboard/    # Power BI report
    ├── images/       # Dashboard previews and database diagram
    └── README.md

## 10. How to Reproduce

1. Obtain the Sample Superstore dataset.
2. Update the data path and execute SQL scripts in numerical order.
3. Open the Power BI report and configure the SQL Server connection.
4. Refresh the data model and explore the dashboards.

## 11. Skills Demonstrated

`SQL` `CTEs` `Window Functions` `Data Cleaning`
`EDA` `Star Schema` `Data Modeling` `Power BI`
`DAX` `RFM Analysis` `Time Intelligence`
`Business Analysis` `Data Visualization`
