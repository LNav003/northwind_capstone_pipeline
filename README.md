# Northwind Traders — End-to-End Enterprise Analytics Pipeline

## Project Overview
This capstone project implements an automated, idempotent end-to-end analytics pipeline built on the classic **Northwind Traders** OLTP dataset. It extracts 11 normalized source tables, loads them 1:1 into a staging schema (`stg`), transforms and upserts them into a dimensional Star Schema data warehouse (`dw`) in MySQL, performs statistical hypothesis testing in Python, and delivers an interactive multi-page Power BI executive dashboard.

## Repository Structure
```text
northwind-capstone-pipeline/
├── data/
│   └── raw/                  # 11 raw CSV files extracted from source
├── sql/
│   ├── 01_create_db_and_schemas.sql
│   ├── 02_create_staging.sql
│   ├── 03_create_warehouse.sql
│   ├── 04_upsert_dimensions.sql
│   └── 05_upsert_fact_sales.sql
├── src/
│   ├── __init__.py
│   ├── config.py
│   ├── db_connector.py
│   ├── stage_raw_data.py
│   └── transform_warehouse.py
├── notebooks/
│   └── statistical_analysis.ipynb
├── reports/
│   ├── northwind_executive_dashboard.pbix
│   ├── northwind_executive_dashboard.pbip
│   ├── northwind_executive_dashboard.SemanticModel/   # TMDL semantic model
│   ├── northwind_executive_dashboard.Report/          # PBIR report layout
│   └── custom_theme_northwind_dashboard.json
├── run_pipeline.py
├── requirements.txt
├── .gitignore
└── README.md
```

## Database Architecture (`stg` & `dw`)
- **`stg` (Staging Schema):** Stores 1:1 raw copies of all 11 source tables without structural modifications. Tables are defined in `02_create_staging.sql` with the original source column names and re-created on every run, so staging always mirrors the source CSVs.
- **`dw` (Data Warehouse Star Schema):**
  - **Fact Table:** `dw.fact_sales` (order line-item metrics, gross/net amounts, discounts, freight).
  - **Dimension Tables:** `dw.dim_customer`, `dw.dim_product`, `dw.dim_employee`, `dw.dim_shipper`, and an independent `dw.dim_date` calendar (`1990-01-01` to `9999-12-31`).
  - **Idempotency:** All warehouse loads use `INSERT ... ON DUPLICATE KEY UPDATE` (`MERGE`/`UPSERT`) logic to guarantee safe, repeatable executions.

## Setup & Execution Instructions
1. Clone the repository and install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
2. Create a `.env` file in the root directory with your MySQL credentials:
   ```env
   DB_HOST=localhost
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=your_mysql_password
   ```
3. Run the end-to-end ETL pipeline (safe to re-run — every load is idempotent):
   ```bash
   python run_pipeline.py
   ```
4. Run the statistical analysis notebook (queries the `dw` schema):
   ```bash
   jupyter notebook notebooks/statistical_analysis.ipynb
   ```
5. Open the dashboard in Power BI Desktop: `reports/northwind_executive_dashboard.pbix` (or the `.pbip` project) and refresh the data source pointing to your MySQL `dw` schema.

## Statistical Findings & Business Recommendations
1. **Discount Impact on Order Quantity (Mann-Whitney U Test):**
   - *Result:* Discounted orders have a significantly higher mean quantity (**27.11**, median **20.00**) compared to non-discounted orders (**21.72**, median **18.00**), with `p < 0.001`.
   - *Recommendation:* Enforce a minimum quantity threshold (**25+ units per line item**) to qualify for discounts, ensuring volume gains offset margin reductions.
2. **Net Revenue Differences Across Categories (Kruskal-Wallis Test):**
   - *Result:* Significant differences exist across the 8 product categories (`H = 85.00`, `p < 0.001`). **Produce** (median **$511.30**) and **Meat/Poultry** (median **$472.00**, mean **$942.33**) generate the highest transaction values, whereas **Beverages** has the highest order frequency (**404** orders) but lowest median (**$251.55**).
   - *Recommendation:* Prioritize inventory availability for Meat/Poultry and Produce, and introduce cross-selling bundles with Beverages to increase average basket size.
3. **Order Volume & Value vs. Shipping Freight (Spearman Correlation & OLS Regression):**
   - *Result:* Strong positive correlation (`r = 0.6530`, `p < 0.001`) and `R² = 0.5886`. Each additional unit adds **~$0.37** and every $100 in order value adds **~$4.12** to shipping freight costs.
   - *Recommendation:* Introduce a minimum order threshold (**$500+**) for free shipping and apply flat shipping fees on smaller orders to protect net margins.
