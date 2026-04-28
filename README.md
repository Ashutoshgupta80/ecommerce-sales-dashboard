# 📊 E-Commerce Sales Dashboard (SQL + Power BI)

## 🚀 Project Overview

This project presents an **end-to-end data analysis pipeline** for an e-commerce business using SQL and Power BI.

The objective is to analyze:

* Sales performance
* Customer behavior
* Product trends
* Delivery efficiency

👉 The goal is to generate **actionable business insights** for better decision-making.

---

## 🎯 Problem Statement

E-commerce businesses generate large volumes of data, but extracting meaningful insights for decision-making can be challenging.

This project solves this by:

* Structuring raw data using SQL
* Performing data cleaning and analysis
* Building an interactive Power BI dashboard

---

## 🛠️ Tech Stack

* **SQL** (MySQL & PostgreSQL)
* **Power BI**
* **Excel / CSV Data**

---

## 📂 Project Structure

```
ecommerce-sales-dashboard/
│
├── data/
│   ├── raw/
│   │   ├── olist_customers_dataset.csv
│   │   ├── olist_orders_dataset.csv
│   │   ├── olist_order_items_dataset.csv
│   │   ├── olist_products_dataset.csv
│   │   └── ...
│   └── processed/
│
├── sql/
│   ├── mysql/
│   │   ├── 01_creating_table.sql
│   │   ├── 02_dataset_load.sql
│   │   ├── 03_data_validation.sql
│   │   ├── 04_data_cleaning.sql
│   │   ├── 05_basic_analysis.sql
│   │   ├── 06_intermediate_analysis.sql
│   │   └── 07_advanced_analysis.sql
│   │
│   └── postgresql/
│       ├── 00_creating_table.sql
│       ├── 01_data_validation.sql
│       ├── 02_data_cleaning.sql
│       ├── 03_basic_analysis.sql
│       ├── 04_intermediate_analysis.sql
│       └── 05_advanced_analysis.sql
│
├── dashboard/
│   └── ecommerce-dashboard.pbix
│
├── images/
│   └── dashboard-preview.png
│
├── README.md
```

---

## 📊 Dashboard Features

* Total Revenue, Orders, Customers
* Average Order Value (AOV)
* Late Delivery Percentage
* Revenue Trend Over Time
* Top Product Categories by Revenue
* Top Customers by Revenue
* Top Cities by Revenue
* Interactive Filters (Category, City, Date)

---

## 🖼️ Dashboard Preview

![Dashboard Preview](images/dashboard-preview.png)

---

## 🔍 Key Insights

* 📈 Revenue shows steady growth over time
* 🏙️ São Paulo is the highest revenue-generating city
* 🛍️ A few product categories contribute the majority of sales
* 🚚 Late delivery rate remains below 10%

---

## 🧠 SQL Analysis Workflow

The project includes structured SQL scripts for:

* Table creation and data loading
* Data validation and quality checks
* Data cleaning and transformation
* Exploratory and advanced analysis

---

## 📂 Dataset

The dataset used is the **Brazilian E-Commerce Public Dataset (Olist)**, which contains detailed information about:

* Customers
* Orders
* Products
* Payments
* Reviews

---

## 📈 Business Value

This dashboard helps:

* Track revenue trends over time
* Identify top-performing products and regions
* Analyze customer contribution
* Monitor delivery performance

---

## 🚀 Conclusion

This project demonstrates a **complete data analytics pipeline** — from raw data processing using SQL to building an interactive dashboard in Power BI — enabling **data-driven decision making**.

---

## 👨‍💻 Author

**Ashutosh Gupta**

* 💼 LinkedIn: https://www.linkedin.com/in/ashutoshgupta80/
* 💻 GitHub: https://github.com/Ashutoshgupta80
