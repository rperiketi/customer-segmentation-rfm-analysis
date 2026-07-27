# Customer RFM Segmentation & At-Risk Revenue Analysis BigQuery,POWER BI, Adv SQL, Python

An end-to-end customer segmentation project using **SQL (BigQuery)**, **Python (K-Means clustering)**, and **Power BI (DAX + dashboarding)** to identify high-value and at-risk customers from e-commerce transaction data.

---

## Business Problem

Not all customers are equal — some drive disproportionate revenue, some are one-time buyers, and some were once valuable but have gone quiet. This project segments customers using the **RFM framework (Recency, Frequency, Monetary)** combined with **K-Means clustering** to answer:

- Who are our most valuable customers?
- Which high-value customers are at risk of churning?
- Where should retention/win-back efforts be focused for maximum revenue impact?

**Key finding:** The "At Risk" segment represents just **8.7% of the customer base** but drives approximately **25% of total revenue** — making it the top priority for win-back campaigns.


**Results in POWER BI Dashboard**

<img width="1137" height="609" alt="Screenshot 2026-07-27 at 3 44 12 PM" src="https://github.com/user-attachments/assets/a0f40e2a-3440-4ff0-83d3-2045137aca4d" />


<img width="1137" height="609" alt="Screenshot 2026-07-27 at 3 44 33 PM" src="https://github.com/user-attachments/assets/697f1c63-ad49-409e-9545-6bd65d1399ca" />


---

## Dataset

**Source:** [`bigquery-public-data.thelook_ecommerce`](https://console.cloud.google.com/marketplace/product/bigquery-public-data/thelook-ecommerce) — a public Google BigQuery dataset containing synthetic but realistic e-commerce transaction data (orders, order items, users, products).

- 66,347 unique customers analyzed
- Tables used: `orders`, `order_items`, `users`

---

## Tech Stack & Pipeline

```
BigQuery (SQL)  →  Python / Colab (K-Means)  →  Power BI (Dashboard)
```

### 1. SQL — Data Cleaning & RFM Calculation (BigQuery)
- Built a layered **CTE pipeline** (`valid_orders` → `order_summary` → `customer_orders` → `rfm_base` → `rfm_scored`) to clean transaction data and calculate Recency, Frequency, and Monetary values per customer
- Used **window functions**: `LAG()` to detect purchase intervals, `SUM() OVER (PARTITION BY ...)` for running customer lifetime value, and `NTILE(5)` to generate quintile-based RFM scores
- Applied `GREATEST()` to handle edge-case negative recency values from data timestamp quirks
- Saved the final query as a live BigQuery **view** (`rfm_analysis.rfm_scored`) for reuse across Python and Power BI

### 2. Python — Clustering (Google Colab)
- Pulled the `rfm_scored` view directly into a Pandas DataFrame via `google-cloud-bigquery`
- **Capped monetary outliers** at the 99th percentile to prevent extreme values from distorting cluster centroids
- Standardized R/F/M features using `StandardScaler`
- Determined optimal cluster count (**k=5**) using both the **elbow method** (inertia) and **silhouette score** (peaked at k=5, ~0.435)
- Fit final **K-Means** model and profiled each cluster's average recency, frequency, and monetary value to assign business-meaningful labels
- Compared K-Means clusters against the simpler quantile-based RFM scoring as a validation check
- Wrote final segment labels back to BigQuery (`rfm_analysis.customer_segments`)

### 3. Power BI — Dashboard & DAX
- Connected directly to BigQuery via the native connector (Import mode)
- Built **5 custom DAX measures**: `Total Revenue`, `Total Customers`, `Avg Customer Value`, `At Risk Revenue`, `% Revenue from Champions`
- Designed an interactive dashboard with: segment distribution (donut), revenue by segment (bar chart), recency/frequency/monetary cluster visualization (scatter), a segment slicer, and a "Top 10 At-Risk Customers by Value" table for actionable targeting

---

## Customer Segments Identified

| Segment | Avg Recency (days) | Avg Frequency | Avg Monetary | Customer Count |
|---|---|---|---|---|
| **Champions** | 309 | 3.4 | $345.80 | 4,056 |
| **At Risk** | 505 | 1.5 | $356.60 | 5,796 |
| **Loyal Customers** | 332 | 2.1 | $124.10 | 12,337 |
| **New / One-Time Buyers** | 339 | 1.0 | $66.90 | 30,148 |
| **Lost / Churned** | 1,489 | 1.1 | $77.80 | 14,010 |

---

## Key Skills Demonstrated

- SQL: CTEs, window functions (`LAG`, `SUM() OVER`, `NTILE`), data cleaning, view creation
- Python: `pandas`, `scikit-learn` (K-Means, `StandardScaler`), model selection (elbow method, silhouette analysis), BigQuery integration
- Power BI: DAX measure authoring, BigQuery connectivity, interactive dashboard design
- Analytics: RFM framework, customer segmentation, outlier handling, cluster interpretation and business storytelling

---

## Repository Structure
```
├── sql/
│   └── rfm_scored_view.sql       # Full CTE + window function query
├── notebooks/
│   └── rfm_clustering.ipynb      # K-Means clustering, elbow/silhouette analysis
├── dashboard/
│   └── customer_segmentation.pbix
└── README.md
```
