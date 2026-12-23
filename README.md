# Data Warehouse Project: ETL Pipeline & Analytics

## Project Overview

This project demonstrates the design and implementation of a modern SQL-based Data Warehouse using Microsoft SQL Server. 
It follows the Medallion Architecture (Bronze, Silver, and Gold layers) to integrate, transform, cleanse, and organize data 
from Customer Relationship Management (CRM) and Enterprise Resource Planning (ERP) systems.

The project implements ETL (Extract, Transform, Load) processes and develops a Star Schema consisting of customer and product dimensions and a sales fact view.

## Project Objective

The primary objective is to use SQL Server to transform raw operational data into a structured, reliable, and analytics-ready modern data warehouse 
that supports data consolidation, reporting, business intelligence, and data-driven decision-making.

## Architecture

The data warehouse follows a three-layer Medallion Architecture: **Bronze** → **Silver** → **Gold**

- **Bronze Layer**: Stores source data from CRM and ERP systems with minimal transformation.
- **Silver Layer**: Data cleansing, remove duplicates, standardization, validation, and transformation.
- **Gold Layer**: Creates dimension and fact views following a Star Schema for reporting and analytics.

## Technologies Used

- **Microsoft SQL Server** – Database management and data warehouse implementation.

- **T-SQL** – Data transformation, stored procedures, and analytical views.

- **SQL Server Management Studio (SSMS)** – Database development and execution.

- **ETL Development** – Extract, Transform, and Load processes.

- **Data Modeling** – Medallion Architecture and Star Schema.

- **Window Functions** – Data deduplication, ranking, and date calculations.

- **SQL Joins** – Integration of CRM and ERP datasets.

## Project Workflow

To execute the data warehouse pipeline:

**1. Create the database**: Create the SQL Server database for the data warehouse.

**2. Create schemas and tables**: Execute the Bronze and Silver DDL scripts.

**3. Load source data**: Import CRM and ERP datasets into the Bronze layer.

**4. Execute Silver ETL**: Run the Silver stored procedure to cleanse and transform the raw datasets.

**5. Create Gold views**: Execute the Gold DDL script to generate analytical dimension and fact views.

**6. Perform data analysis**: Query the Gold views to generate business insights and support reporting.

## Project Outcomes

The resulting data warehouse provides:
1. A centralized and integrated view of customer, product, and sales information.
2. Improved data consistency through standardization and cleansing.
3. Better analytical accessibility through dimensional modeling.
4. A foundation for business intelligence dashboards and reporting.
5. Reusable SQL-based ETL processes.




...

