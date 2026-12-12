-- ============================================================================
-- PesaPap Fintech Growth Analytics (Week 5 / Assignment 5)
-- Database: pesapap.db (tables: users, transactions, experiment)
-- ============================================================================

-- VALIDATION QUERY: Identify and quantify transactions recorded before the user's signup_date (txn_date < signup_date)
SELECT
    COUNT(*) AS total_transactions,
    SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) AS invalid_pre_signup_txns,
    SUM(CASE WHEN t.txn_date >= u.signup_date THEN 1 ELSE 0 END) AS valid_post_signup_txns,
    ROUND(100.0 * SUM(CASE WHEN t.txn_date < u.signup_date THEN 1 ELSE 0 END) / COUNT(*), 2) AS invalid_pct,
    ROUND(SUM(CASE WHEN t.txn_date < u.signup_date THEN t.amount ELSE 0 END), 2) AS invalid_gtv_kes
FROM transactions t
JOIN users u ON t.user_id = u.user_id;

-- Create reusable view of valid post-signup transactions
DROP VIEW IF EXISTS valid_transactions;
CREATE VIEW valid_transactions AS
SELECT
    t.txn_id,
    t.user_id,
    u.signup_date,
    u.county,
    u.acquisition_channel,
    t.txn_date,
    t.product,
    t.amount
FROM transactions t
JOIN users u ON t.user_id = u.user_id
WHERE t.txn_date >= u.signup_date;


-- QUESTION A: What are PesaPap's headline platform KPIs (registered users, active users, activation rate, valid transactions, total GTV, and average transaction value)?
SELECT
    (SELECT COUNT(*) FROM users) AS total_registered_users,
    COUNT(DISTINCT user_id) AS active_transacting_users,
    ROUND(100.0 * COUNT(DISTINCT user_id) / (SELECT COUNT(*) FROM users), 2) AS activation_rate_pct,
    COUNT(txn_id) AS total_valid_transactions,
    ROUND(SUM(amount), 2) AS total_gtv_kes,
    ROUND(AVG(amount), 2) AS avg_transaction_value_kes
FROM valid_transactions;


-- QUESTION B: How do transaction volume, Gross Transaction Value (GTV), revenue share, and average ticket size compare across products?
SELECT
    product,
    COUNT(txn_id) AS txn_count,
    COUNT(DISTINCT user_id) AS unique_users,
    ROUND(SUM(amount), 2) AS total_gtv_kes,
    ROUND(100.0 * SUM(amount) / (SELECT SUM(amount) FROM valid_transactions), 2) AS gtv_share_pct,
    ROUND(AVG(amount), 2) AS avg_amount_kes
FROM valid_transactions
GROUP BY product
ORDER BY total_gtv_kes DESC;


-- QUESTION C: Which counties drive the highest user adoption, transaction volume, and Gross Transaction Value (GTV)?
SELECT
    u.county,
    COUNT(DISTINCT u.user_id) AS registered_users,
    COUNT(DISTINCT vt.user_id) AS active_users,
    COUNT(vt.txn_id) AS valid_txns,
    ROUND(COALESCE(SUM(vt.amount), 0), 2) AS total_gtv_kes,
    ROUND(COALESCE(SUM(vt.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS arpu_kes
FROM users u
LEFT JOIN valid_transactions vt ON u.user_id = vt.user_id
GROUP BY u.county
ORDER BY total_gtv_kes DESC;


-- QUESTION D: How do acquisition channels compare in user signups, activation rate, and revenue per acquired user?
SELECT
    u.acquisition_channel,
    COUNT(DISTINCT u.user_id) AS total_signups,
    COUNT(DISTINCT vt.user_id) AS activated_users,
    ROUND(100.0 * COUNT(DISTINCT vt.user_id) / COUNT(DISTINCT u.user_id), 2) AS activation_rate_pct,
    COUNT(vt.txn_id) AS total_txns,
    ROUND(COALESCE(SUM(vt.amount), 0), 2) AS total_gtv_kes,
    ROUND(COALESCE(SUM(vt.amount), 0) / COUNT(DISTINCT u.user_id), 2) AS gtv_per_signup_kes
FROM users u
LEFT JOIN valid_transactions vt ON u.user_id = vt.user_id
GROUP BY u.acquisition_channel
ORDER BY total_gtv_kes DESC;


-- QUESTION E: Who are the top 10 highest-value PesaPap customers by cumulative valid transaction spend?
SELECT
    vt.user_id,
    vt.county,
    vt.acquisition_channel,
    vt.signup_date,
    COUNT(vt.txn_id) AS total_txns,
    ROUND(SUM(vt.amount), 2) AS lifetime_gtv_kes,
    ROUND(AVG(vt.amount), 2) AS avg_txn_kes,
    MAX(vt.txn_date) AS last_txn_date
FROM valid_transactions vt
GROUP BY vt.user_id, vt.county, vt.acquisition_channel, vt.signup_date
ORDER BY lifetime_gtv_kes DESC
LIMIT 10;


-- QUESTION F: How do Experiment Group A (Control) and Group B (Simplified Sign-Up) compare in sample balance and conversion rate?
SELECT
    e."group" AS experiment_group,
    COUNT(e.user_id) AS assigned_users,
    ROUND(100.0 * COUNT(e.user_id) / (SELECT COUNT(*) FROM experiment), 2) AS sample_share_pct,
    SUM(e.converted) AS converted_users,
    ROUND(100.0 * AVG(e.converted), 2) AS conversion_rate_pct
FROM experiment e
GROUP BY e."group"
ORDER BY e."group";


-- QUESTION G: What is PesaPap's monthly Gross Transaction Value (GTV) trend, month-over-month growth rate, and growth regime? (Uses CTE, LAG, and CASE WHEN)
WITH monthly_metrics AS (
    SELECT
        SUBSTR(txn_date, 1, 7) AS txn_month,
        COUNT(txn_id) AS txn_count,
        COUNT(DISTINCT user_id) AS monthly_active_users,
        ROUND(SUM(amount), 2) AS monthly_gtv_kes
    FROM valid_transactions
    GROUP BY SUBSTR(txn_date, 1, 7)
),
monthly_growth AS (
    SELECT
        txn_month,
        txn_count,
        monthly_active_users,
        monthly_gtv_kes,
        LAG(monthly_gtv_kes) OVER (ORDER BY txn_month) AS prev_month_gtv_kes
    FROM monthly_metrics
)
SELECT
    txn_month,
    txn_count,
    monthly_active_users,
    monthly_gtv_kes,
    prev_month_gtv_kes,
    ROUND(
        100.0 * (monthly_gtv_kes - prev_month_gtv_kes) / NULLIF(prev_month_gtv_kes, 0),
        2
    ) AS mom_growth_pct,
    CASE
        WHEN prev_month_gtv_kes IS NULL THEN 'Baseline Month'
        WHEN monthly_gtv_kes > prev_month_gtv_kes * 1.10 THEN 'Strong Expansion (>10%)'
        WHEN monthly_gtv_kes >= prev_month_gtv_kes THEN 'Moderate Growth (0-10%)'
        ELSE 'Monthly Contraction (<0%)'
    END AS growth_classification
FROM monthly_growth
ORDER BY txn_month;


-- QUESTION H: How quickly do users place repeat transactions after a prior transaction, and how are transactions distributed across repeat-cadence tiers? (Uses CTE, LAG, and CASE WHEN)
WITH ordered_user_txns AS (
    SELECT
        user_id,
        txn_id,
        txn_date,
        amount,
        LAG(txn_date) OVER (PARTITION BY user_id ORDER BY txn_date, txn_id) AS prev_txn_date
    FROM valid_transactions
),
cadence_classified AS (
    SELECT
        user_id,
        txn_id,
        amount,
        CAST(JULIANDAY(txn_date) - JULIANDAY(prev_txn_date) AS INTEGER) AS days_since_prev_txn,
        CASE
            WHEN prev_txn_date IS NULL THEN '1. First Transaction'
            WHEN (JULIANDAY(txn_date) - JULIANDAY(prev_txn_date)) <= 7 THEN '2. Fast Repeat (0-7 days)'
            WHEN (JULIANDAY(txn_date) - JULIANDAY(prev_txn_date)) <= 30 THEN '3. Regular Repeat (8-30 days)'
            ELSE '4. Slow Repeat (>30 days)'
        END AS repeat_cadence_tier
    FROM ordered_user_txns
)
SELECT
    repeat_cadence_tier,
    COUNT(txn_id) AS txn_count,
    ROUND(100.0 * COUNT(txn_id) / (SELECT COUNT(*) FROM cadence_classified), 2) AS share_of_txns_pct,
    ROUND(AVG(days_since_prev_txn), 1) AS avg_days_gap,
    ROUND(SUM(amount), 2) AS tier_gtv_kes
FROM cadence_classified
GROUP BY repeat_cadence_tier
ORDER BY repeat_cadence_tier;
