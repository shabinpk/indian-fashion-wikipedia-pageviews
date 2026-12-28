# Indian Fashion Brand Interest: Wikipedia Pageviews (2025–2026)

An end-to-end analytics project tracking consumer brand interest across major Indian apparel brands (**Fabindia**, **Louis Philippe**, **Max Fashion**, **Peter England**) alongside global benchmarks (**H&M**, **Zara**) using daily Wikimedia Pageviews API data (`2025-01-01` to `2026-12-22`).

![Dashboard Overview](assets/dashboard_overview.png)

---

## Project Summary & Key Metrics
- **Dataset Scope:** `12,978` total rows | `0` blank cells | `1,249` zero-view days (`2025-01-01` to `2026-12-22`)
- **Indian Brands Total Views:** `329,601` (`~330K`), averaging `457.14` daily views across 4 active brands
- **Global Benchmarks Total Views:** `1,711,275` (`H&M` and `Zara`, filtered out on the main report page via `market_scope = Indian` to preserve regional scale)
- **Peak Single-Day Views:** `2,894` (Indian brands) vs. `4,801` (Global benchmarks)
- **Festival Demand Leader:** **Navratri / Diwali** leads average daily interest (`~550` avg daily views)
- **Device Split:** Heavily mobile-web driven — `67.20%` mobile-web overall (`81.28%` Peter England, `81.16%` Louis Philippe, `78.85%` Max Fashion, `69.57%` Fabindia) vs. `31.07%` desktop and `1.73%` mobile-app

---

## Repository Structure

```text
indian-fashion-wikipedia-pageviews/
├── scripts/fetch_csv.py
├── data/wiki_fashion_pageviews.csv
├── sql/01_schema_and_star_model.sql
├── powerbi/indian_fashion_brand_interest.pbix
└── assets/
    ├── dashboard_overview.png
    ├── eda_summary_tables.png
    └── star_schema_architecture.png
```

## Ingestion & Profiling Workflow
1. **API Extraction (`scripts/fetch_csv.py`):** Pulls daily pageviews from `wikimedia.org/api/rest_v1/metrics/pageviews/per-article/` across `desktop`, `mobile-web`, and `mobile-app` for 6 entities (`Max_Fashion`, `Louis_Philippe_(brand)`, `Peter_England`, `Fabindia`, `Zara_(retailer)`, `H%26M`) and writes `wiki_fashion_pageviews.csv`.
2. **Excel Sanity Checks:** Profiled completeness before SQL loads:
   - **Summary Block:** Verified `12,978` rows, `0` blanks, `1,249` zero-view rows, date range, and peak scale.
   - **Segment & Brand Hierarchy Pivot:** Verified segment rollups (`Ethnic & Lifestyle`, `Formal & Smart-Casual`, `Value Fashion`) and Indian vs. global scale.
   - **Access Type Pivot (% of Row Total):** Confirmed `mobile-app` was under `2%` across all brands, explaining most zero-view entries.

## Data Model (PostgreSQL Star Schema)
Loaded into `raw.wiki_fashion_pageviews` and modeled into `analytics` (`sql/01_schema_and_star_model.sql`):
- **`analytics.fact_pageviews`:** Fact table (`view_date`, `brand_id`, `access_id`, `views`) with foreign keys to all dimensions.
- **`analytics.dim_dates`:** Daily calendar via `generate_series` (`2025-01-01` to `2026-12-22`), marked as a Date Table in Power BI.
- **`analytics.dim_brand`:** Brand metadata (`brand_id`, `brand_name`, `article_title`, `segment`, `market_scope`).
- **`analytics.dim_access`:** Channel lookup (`access_id`, `access_type`).

## Key DAX Logic
- **`Festival Period` (Calculated Column in `dim_dates`):** Maps exact 14-day pre-festival browsing windows leading up to Holi, Eid al-Fitr, Vishu, Onam, Navratri/Diwali, and Christmas/Year-End, evaluated with `Avg Daily Views` to normalize for window length.
- **`% Share of Views`:** Uses `CALCULATE` with `ALL('analytics dim_access')` so device splits stay locked to `0%–100%` across brands.
- **`Active Brands`:** `DISTINCTCOUNT('analytics dim_brand'[brand_name])`

## Refresh & Future Automation Plan
- **Current Workflow:** Static historical extract (`2025-01-01` to `2026-12-22`), Excel sanity check, manual CSV import into PostgreSQL 18 (`raw`), SQL Star Schema build (`analytics`), and Power BI Desktop refresh.
- **Manual Monthly Update Steps:**
  1. Update `START_DATE` / `END_DATE` in `scripts/fetch_csv.py` and pull new rows.
  2. Append the CSV into `raw.wiki_fashion_pageviews` via pgAdmin.
  3. Insert new dates/rows into `analytics.dim_dates` and `analytics.fact_pageviews`.
  4. Refresh in Power BI Desktop.
- **V2 Automation Roadmap (Not Implemented Yet):**
  - Dynamic rolling dates in Python + `psycopg2` direct loads into `raw` (removing manual CSV imports).
  - Unique constraints with `ON CONFLICT DO NOTHING` or staging merges to prevent duplicates.
  - Scheduled execution via Windows Task Scheduler (or cron) and Power BI Service scheduled refresh.
