# Sales Performance & Operations Analytics Dashboard

An end-to-end Business Intelligence and Data Analytics project built using **Python, MS SQL Server, Excel, and Power BI**. The pipeline cleans and transforms 150K+ e-commerce transactional records, integrates regional sales targets and business unit mappings, and delivers a 3-page interactive executive dashboard secured with Row-Level Security (RLS).

---

## Architecture & Tech Stack

* **Python (Pandas):** Initial data validation, duplicate removal, `DD-MM-YYYY` date parsing, null handling, and schema trimming.
* **MS SQL Server (T-SQL):** Data warehousing (`SalesobsDB`), data quality remediation, and an automated Stored Procedure (`sp_GetSalesAndOpsData`) using CTEs, `INNER JOIN`s, `CASE` SLA logic, and `DENSE_RANK()` window functions.
* **Microsoft Excel:** Structured reference tables (`tbl_BusinessUnits` and `tbl_RegionalTargets`) mapping product categories into 5 Business Units and defining regional annual revenue targets.
* **Power BI (Power Query & DAX):** Automated ETL consolidation from SQL Server + Excel, Star Schema modeling with a dedicated `DimDate` table, custom DAX measures, and role-based Row-Level Security (RLS).

---

## Dataset Overview

*Source: E-Commerce Sales & Customer Analytics Dataset (Kaggle)*

| Table | Role | Description |
| :--- | :--- | :--- |
| `Orders` | Order & Ops Fact | 150K+ orders with order dates, channels, warehouses, delivery days, and return statuses |
| `OrderItems` | Financial Fact | Line-item revenue, discounts, taxes, product costs, and profit |
| `Customers` | Dimension (`Dim`) | Customer demographics, segments (`Consumer`, `Premium`), and regions |
| `Products` | Dimension (`Dim`) | Product catalog across 20+ product lines (`product_subcategory`) and brands |
| `Business_Targets_Mapping.xlsx` | Reference Input | 5 Business Units, departments, regional revenue targets, and manager metadata |

---

## Key Metrics (DAX)

* **Gross Revenue:** `SUM(FactSalesOps[gross_sales])`
* **Profit Margin %:** `DIVIDE([Total Profit], [Gross Revenue], 0)`
* **YoY Growth %:** Year-over-year revenue variance using `SAMEPERIODLASTYEAR(DimDate[Date])`
* **Customer Retention Rate:** Percentage of customers with more than one unique order (`Repeat Customers / Total Customers`)
* **Target Achievement %:** Actual Gross Revenue vs. Excel Regional Targets linked via `TREATAS()`
* **Operations KPIs:** `On-Time Delivery %` (comparing actual vs. estimated delivery days) and `Return Rate %`

---

## Dashboard Pages

### 1. Executive Sales Overview
Tracks top-level KPIs (`Gross Revenue`, `Profit Margin %`, `YoY Growth %`, `Customer Retention Rate`), monthly revenue trends vs. prior year, performance across 5 Business Units, and sales channel distribution (`Mobile App`, `Website`, `Marketplace`, `Social Media`).
![Executive Sales Overview](images/page1_executive_overview.png)

### 2. Regional & Product Performance
Compares Actual vs. Target Revenue by region, highlights Top 10 Brands by revenue, and breaks down profitability across 20+ product lines (`product_subcategory`) with conditional formatting.
![Regional & Product Performance](images/page2_regional_product.png)

### 3. Operations & Customer Analytics
Monitors fulfillment efficiency (`On-Time Delivery %`, `Return Rate %`, `Avg Delivery Days`), warehouse SLA compliance (`On Time` vs. `Delayed`), customer segment revenue, and a regional target scorecard.
![Operations & Customer Analytics](images/page3_operations_customer.png)

### 4. Data Model & Row-Level Security (RLS)
* **Star Schema:** 1-to-Many relationships linking `DimDate`, `Customers`, and `Products` to `FactSalesOps`.
* **RLS Roles:** Configured dynamic region-level (`North_Region_Manager`, `South_Region_Manager`, etc.) and department-level (`Consumer_Tech_Dept`) access controls tested via **View as**.
![Data Model](images/data_model.png)

---

## Repository Structure

```text
├── scripts/
│   ├── 01_data_cleaning.py              # Pandas preprocessing script
│   └── 02_sql_transformations.sql       # Table checks, null remediation & Stored Procedure
├── data/
│   └── Business_Targets_Mapping.xlsx    # Excel Business Unit & Regional Targets template
├── dashboard/
│   └── Sales_Performance_Operations_Dashboard.pbix
├── images/
│   ├── page1_executive_overview.png
│   ├── page2_regional_product.png
│   ├── page3_operations_customer.png
│   └── data_model.png
└── README.md
