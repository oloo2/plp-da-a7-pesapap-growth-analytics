# PesaPap Fintech Growth Analytics (`plp-da-a7-pesapap-growth-analytics`)

## Project Summary
End-to-end growth analytics, SQL data modeling, customer segmentation, cohort retention, and onboarding A/B experiment evaluation for **PesaPap**, a Kenyan mobile-money fintech start-up. Using deterministic synthetic telemetry (`seed 77`), this repository audits data integrity (`txn_date < signup_date`), answers core growth questions in SQL (`sql/queries.sql`), builds an executive KPI scorecard, segments users via RFM and monthly cohort retention, and delivers an executive rollout recommendation (`reports/growth_memo.md`).

## Database Schema & Key Relationships (`pesapap.db`)
| Table | Description | Primary Key (PK) | Foreign Key (FK) | Key Columns |
| :--- | :--- | :--- | :--- | :--- |
| **`users`** | Registered PesaPap user accounts and acquisition metadata (3,000 rows). | `user_id` | — | `signup_date`, `county`, `acquisition_channel` |
| **`transactions`** | Mobile-money product transactions across Airtime, Bill Pay, Send Money, and Merchant Pay (12,000 raw rows). | `txn_id` | `user_id` -> `users.user_id` | `txn_date`, `product`, `amount` |
| **`experiment`** | Onboarding A/B test assignment (`A` Control vs. `B` Simplified Sign-Up) and conversion flag (3,000 rows). | `user_id` | `user_id` -> `users.user_id` | `group`, `converted` |

## Key Findings & Headline Recommendation
- **Headline Recommendation:** **Roll out the simplified sign-up screen (Group B) to 100% of new PesaPap users**, paired with a 14-to-30-day post-launch guardrail monitor on KYC completion pass rates, payment failure rates, and 30-day repeat transaction retention.
- **Experiment Lift:** Group B converted at **13.81%** vs. **10.46%** in Group A (**+3.34%** absolute lift, **+31.96%** relative lift; $\chi^2 = 7.8197$, **$p = 0.0052$**, 95% CI **[+1.01%, +5.67%]**), generating ~**100 incremental converted users** and ~**KES 403,416** in incremental GTV per 3,000 sign-ups.
- **Data Integrity & Core KPIs:** Excluded **3,737 pre-signup transactions (31.14%)** (`txn_date < signup_date`), leaving **8,263 valid transactions**, **2,716 active users** (90.53% activation rate), **KES 10,956,778.00** in validated GTV, **KES 1,326.00** ATV, and **KES 4,034.16** active-user ARPU (led by **Send Money**, **Mombasa**, and **Search**).

## How to Run
```bash
# 1. Create and activate virtual environment
python3 -m venv .venv
source .venv/bin/activate

# 2. Install required Python libraries
pip install -r requirements.txt

# 3. Generate deterministic datasets (seed 77)
python generate_data.py

# 4. Run the full SQL + Python analysis notebook top-to-bottom
jupyter nbconvert --to notebook --execute --inplace pesapap_analysis.ipynb
```
