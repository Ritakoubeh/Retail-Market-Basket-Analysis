# 🛒 Retail Market Basket Analysis & Cross-Selling Optimization

**Tech Stack:** `MySQL` • `Python (Pandas, MLxtend)` • `Power BI (DAX, Power Query)`

## 📌 Overview
An end-to-end Market Basket Analysis on **522,064 retail transactions** to uncover co-purchasing patterns, resolve database anomalies, and quantify the commercial ROI of product bundling.

## 🔍 Key Highlights & Results
* **Data Cleaning:** Audited and filtered raw SQL data down to **514,270 valid records** across **19,559 unique baskets** (Baseline AOV: **£525.46** | Total Revenue: **£10.28M**).
* **Apriori Modeling:** Extracted **152 association rules** (`Min Support = 0.02`, `Min Confidence = 0.30`), led by the **Regency Teacup set** (**Lift: 18.74**, **Confidence: 90.3%**).
* **Seasonal Shifts (UK Q4):** Identified distinct monthly transitions from *Tea Sets (Sep–Oct)* to *Christmas Decor (Nov)* and *Winter Gifts (Dec)*.
* **Commercial Break-Even:** A **5% bundle discount** on the core Regency Teacup rule breaks even at just **7 conversions out of 55 missed baskets (12.7%)**, validated at **84.9% confidence** on temporal holdout data.

## 📂 Repository Structure
* `CDACL-005_SQL_Scripts.sql` — Database profiling and root-cause diagnostic queries.
* `CDACL-005_Python_Market_Basket_Analysis_ReemKoubeh.ipynb` — Data cleaning, Apriori modeling, seasonal analysis, and financial validation.
* `CDACL-005_PowerBI_Dashboard.pbix` — 5-page interactive executive dashboard.
* `CDACL-005_Project_Documentation.pdf` — Complete technical report.
* `CDACL-005_Project_Presentation.pdf` — Executive presentation (slide deck).
