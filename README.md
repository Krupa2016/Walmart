# Walmart End-to-End Retail Data Pipeline (BigQuery, dbt & Apache Airflow)

An end-to-end modern data engineering pipeline built on **Google BigQuery**, **dbt Core**, and **Apache Airflow (Docker)**. This project ingests raw Walmart retail CSV datasets into a Medallion architecture (`Bronze → Silver → Gold`), implements Slowly Changing Dimensions (SCD Type 2) for historical tracking, resolves join fan-out anomalies, and produces BI-ready analytical marts.

---

## Architecture Overview

```text
┌─────────────┐     ┌──────────────────┐     ┌────────────────────────┐     ┌─────────────────────────────┐
│  Raw CSVs   │────▶│  Bronze Layer    │────▶│  Silver Layer (dbt)    │────▶│  Gold Layer (dbt)           │
│  (6 Files)  │     │  (BigQuery Raw)  │     │                        │     │                             │
└─────────────┘     └──────────────────┘     │ • silver_t (Cleaned)   │     │ • SCD Type 2 Dimensions     │
                                             │ • silver_b (OBT)       │     │ • Fact Orders               │
                                             └────────────────────────┘     │ • Analytical Business Marts │
                                                                            └─────────────────────────────┘
                                                      ▲                                   ▲
                                                      └──────── Orchestrated by ──────────┘
                                                               Apache Airflow 3.2
```

### Data Layers
1. **Bronze (`bronze`)**: Raw tables (`customers`, `stores`, `products`, `employees`, `orders`, `order_items`) loaded directly from CSV files into BigQuery (`asia-south1`).
2. **Silver Transformed (`silver_t`)**: Cleaned, standardized, and deduplicated entity tables using `QUALIFY ROW_NUMBER()`, standardized text casing, boolean type casting, and incremental/full-refresh load support.
3. **Silver One Big Table (`silver_b`)**: A denormalized `obt_b` table joining orders, line items, customers, products, and stores—enriched with computed time dimensions (`order_date`, `order_hour`) and pricing metrics (`price_variance`, `is_discounted`).
4. **Gold (`gold`)**:
   * **SCD Type 2 Snapshots**: Tracks historical changes across `dim_products`, `dim_customers`, `dim_stores`, `dim_employees`, and `dim_orders` using dbt snapshots (`dbt_valid_from`, `dbt_valid_to`).
   * **Fact Table**: `fact_orders` at the order line-item grain.
   * **Analytical Marts**:
     * `dim_date`: Calendar dimension for weekday/weekend and quarterly slicing.
     * `mart_daily_store_sales`: Daily net revenue, Average Order Value (AOV), units sold, and cancellation rates per store.
     * `mart_product_performance`: Product and category revenue share, sales volume, and discount impact.
     * `mart_customer_rfm`: Customer segmentation (`VIP`, `Loyal`, `Promising`, `At-Risk`, `Inactive`) based on Recency, Frequency, and Monetary value.

---

## Key Engineering Improvements

* **Resolved Revenue Inflation (Fan-Out Fix)**: Eliminated a many-to-many join between `orders` and `employees` on `store_id` in the One Big Table (`obt_b`), preventing line-item revenue from multiplying by store headcount while preserving employee history independently via `dim_employees`.
* **Idempotent Deduplication**: Added window-function deduplication (`QUALIFY ROW_NUMBER() OVER (PARTITION BY id ORDER BY updated_timestamp DESC) = 1`) in `silver_t` so re-running ingestion tasks never creates duplicate primary keys.
* **Custom Schema Macro**: Overrode dbt's default `generate_schema_name` macro so BigQuery datasets map cleanly to `bronze`, `silver_t`, `silver_b`, and `gold` without environment prefixes.

---

## Tech Stack

* **Cloud Data Warehouse**: Google BigQuery (`asia-south1`)
* **Transformation & Modeling**: dbt Core (`dbt-bigquery`)
* **Orchestration**: Apache Airflow 3.2 (Docker Compose)
* **Package Management**: `uv` / Python 3.11+
* **CLI & Auth**: Google Cloud SDK (`gcloud`, `bq`, Application Default Credentials)

---

## Project Structure

```text
Walmart/
├── walmart_dataset/              # Source CSV files (customers, stores, products, employees, orders, order_items)
├── walmart_project/              # dbt project directory
│   ├── macros/
│   │   └── custom_schema.sql     # Custom BigQuery dataset naming macro
│   ├── models/
│   │   ├── source/
│   │   │   └── sources.yml       # Bronze source definitions
│   │   ├── silver_t/             # Cleaned & deduplicated entity models + schema tests
│   │   ├── silver_b/
│   │   │   └── obt_b.sql         # Denormalized One Big Table (OBT)
│   │   └── gold/
│   │       ├── ephemeral/        # Ephemeral dimension models feeding SCD2 snapshots
│   │       ├── fact/
│   │       │   └── fact_orders.sql
│   │       └── marts/            # BI-ready aggregate marts & dim_date
│   ├── snapshots/                # SCD Type 2 snapshot YAML definitions
│   └── dbt_project.yml
├── airflow/                      # Airflow Docker setup & DAGs
│   ├── dags/
│   │   └── orchestrate.py        # End-to-end ingestion + dbt pipeline DAG
│   ├── Dockerfile
│   ├── requirements.txt
│   └── docker-compose.yaml
└── .gitignore
```

---

## Getting Started

### 1. Prerequisites
* Google Cloud Platform project with BigQuery API enabled
* Google Cloud CLI (`gcloud` & `bq`) installed and authenticated
* Python 3.11+ (`uv` or `venv`) and Docker Desktop

### 2. Authenticate with GCP & Create Bronze Dataset
```bash
gcloud auth login
gcloud config set project <YOUR_PROJECT_ID>
gcloud services enable https://googleapis.com
gcloud auth application-default login
gcloud auth application-default set-quota-project <YOUR_PROJECT_ID>

bq mk --location=asia-south1 --dataset <YOUR_PROJECT_ID>:bronze
```

### 3. Configure dbt Profile
Ensure `~/.dbt/profiles.yml` (or `%USERPROFILE%\.dbt\profiles.yml` on Windows) contains:
```yaml
walmart_project:
  target: dev
  outputs:
    dev:
      type: bigquery
      method: oauth
      project: <YOUR_PROJECT_ID>
      dataset: silver_t
      location: asia-south1
      threads: 4
```

### 4. Run the dbt Pipeline Manually
```bash
cd walmart_project
dbt debug
dbt run --select silver_t
dbt test --select silver_t
dbt run --select silver_b
dbt snapshot
dbt run --select gold
```

### 5. Run Automated Orchestration with Airflow
```bash
cd airflow
docker compose up airflow-init
docker compose up -d --build
```
Open `http://localhost:8080`, log in (`airflow` / `airflow`), unpause the `orchestrate` DAG, and trigger a run.

---

## Testing SCD Type 2 Historical Tracking
To verify historical versioning:
1. Update a product's `price` and `updated_timestamp` in `walmart_dataset/products.csv`.
2. Re-run the pipeline (or trigger the Airflow DAG).
3. Query the snapshot table in BigQuery:
   ```sql
   SELECT product_id, product_name, price, dbt_valid_from, dbt_valid_to
   FROM gold.dim_products
   WHERE product_id = 1;
   ```
   BigQuery will display two rows: the closed historical record (`dbt_valid_to` set to the update timestamp) and the active current record (`9999-12-31`).
