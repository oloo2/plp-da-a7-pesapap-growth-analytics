# PesaPap Growth Experiment Memo: Simplified Sign-Up Screen Rollout

## Result
- **Experiment Design & Balance:** 3,000 new PesaPap users were randomized into **Group A (Control — existing sign-up flow; n = 1,443)** and **Group B (Treatment — simplified sign-up screen; n = 1,557)**, with balanced sample sizes and covariate distributions across counties and acquisition channels.
- **Conversion Rate Lift:** Group B converted at **13.81%** (215/1,557) compared to **10.46%** (151/1,443) in Group A—an absolute lift of **+3.34% percentage points** and a **+31.96% relative lift**.
- **Statistical Significance:** A two-proportion chi-square test yields **$\chi^2 = 7.8197$**, **$p = 0.0052$** ($< 0.05$), with a 95% confidence interval for the lift of **[+1.01%, +5.67%]**. We reject $H_0$ and confirm a statistically significant conversion improvement.

## Impact
- **Incremental Activated Users:** Shipping the simplified sign-up screen to 100% of users generates approximately **100 incremental converted users** per 3,000 sign-ups.
- **Projected Gross Transaction Volume (GTV):** At PesaPap post-validation Average Revenue Per Active User (**KES 4,034.16**), this conversion gain translates to roughly **KES 403,416** in incremental GTV per 3,000 sign-ups (~**KES 1,210,248** annualized at PesaPap current H1 2026 acquisition run-rate).
- **Core Revenue Drivers:** Validated transaction volume is anchored by **Send Money** (**KES 3,823,065**, **34.9%** of GTV), **Mombasa** county (**KES 2,443,557**), and **Search** acquisition (**KES 2,943,194**), compounding volume in PesaPap highest-performing corridors.

## Recommendation
- **Roll out the simplified sign-up screen (Group B) to 100% of new PesaPap users**, accompanied by a **14-to-30-day post-launch guardrail monitor** tracking KYC completion pass rates, payment failure rates, and 30-day repeat transaction retention.
- **Prioritize High-Yield Acquisition & Reactivation:** Double down on **Search** acquisition campaigns and deploy targeted reactivation nudges to high-spend **At Risk** users identified in the RFM segmentation.

## Caveats
- **Downstream Retention Not Yet Measured:** The experiment tracked initial conversion only; post-rollout monitoring must verify that users acquired through the streamlined flow retain at the same 30- and 60-day transaction cadence as Control users.
- **Novelty & Window Effects:** Results reflect a single H1 2026 testing cohort and should be re-checked after 30 days to ensure initial gains persist beyond early novelty effects.
- **Upstream Timestamp Sync Bug:** Data validation revealed **3,737 of 12,000 raw transactions (31.14%)** carried timestamps earlier than `signup_date` (`txn_date < signup_date`) and were excluded. Engineering must resolve client/server clock synchronization before automated experiment pipelines rely on raw telemetry.
