-- ============================================================
-- GTIS ANALYTICAL QUERIES
-- 10 queries that demonstrate Economics & Trade Finance expertise
-- Each maps to a real-world 2026 research question
-- ============================================================
 
USE gtis;
 
-- ────────────────────────────────────────────────────────────
-- Q1: TRADE DIVERSION ANALYSIS
--     Has the China+1 strategy actually shifted semiconductor
--     flows to Vietnam? (Classic trade diversion metric)
-- ────────────────────────────────────────────────────────────

SELECT
    tf.flow_year,
    tf.reporter_id                                                  AS exporter,
    SUM(tf.export_value_mn)                                         AS total_exports_mn,
    LAG(SUM(tf.export_value_mn))
        OVER (PARTITION BY tf.reporter_id ORDER BY tf.flow_year)    AS prev_year_exports_mn,
    ROUND(
        (SUM(tf.export_value_mn)
         - LAG(SUM(tf.export_value_mn))
             OVER (PARTITION BY tf.reporter_id ORDER BY tf.flow_year))
        / NULLIF(LAG(SUM(tf.export_value_mn))
             OVER (PARTITION BY tf.reporter_id ORDER BY tf.flow_year), 0) * 100
    , 2)                                                            AS yoy_growth_pct
FROM  trade_flows  tf
JOIN  products     p  ON tf.hs_code = p.hs_code
WHERE p.sector       = 'Semiconductors'
  AND tf.partner_id  = 'USA'
  AND tf.reporter_id IN ('CHN','VNM','KOR','MEX')
GROUP BY tf.flow_year, tf.reporter_id
ORDER BY tf.reporter_id, tf.flow_year;

-- ────────────────────────────────────────────────────────────
-- Q2: TARIFF IMPACT ON BILATERAL TRADE
--     Window function to compute trade-flow change before
--     and after a tariff event takes effect
-- ────────────────────────────────────────────────────────────
SELECT
    te.imposing_id,
    te.target_id,
    te.hs_code,
    te.tariff_type,
    te.tariff_rate_pct,
    te.effective_dt,
    AVG(CASE WHEN MAKEDATE(tf.flow_year,1) < te.effective_dt
             THEN tf.export_value_mn END)  AS avg_pre_tariff_exports_mn,
    AVG(CASE WHEN MAKEDATE(tf.flow_year,1) >= te.effective_dt
             THEN tf.export_value_mn END)  AS avg_post_tariff_exports_mn,
    ROUND(
        (AVG(CASE WHEN MAKEDATE(tf.flow_year,1) >= te.effective_dt
                  THEN tf.export_value_mn END)
       - AVG(CASE WHEN MAKEDATE(tf.flow_year,1) < te.effective_dt
                  THEN tf.export_value_mn END))
       / NULLIF(AVG(CASE WHEN MAKEDATE(tf.flow_year,1) < te.effective_dt
                  THEN tf.export_value_mn END), 0) * 100
    , 1)                                   AS trade_change_pct
FROM  tariff_events  te
JOIN  trade_flows    tf
      ON  tf.reporter_id = te.target_id
      AND tf.partner_id  = te.imposing_id
      AND tf.hs_code     = te.hs_code
GROUP BY te.event_id, te.imposing_id, te.target_id,
         te.hs_code, te.tariff_type, te.tariff_rate_pct, te.effective_dt
HAVING avg_pre_tariff_exports_mn IS NOT NULL
ORDER BY ABS(trade_change_pct) DESC;
 
 
-- ────────────────────────────────────────────────────────────
-- Q3: SOUTH-SOUTH TRADE EXPANSION
--     Which developing-to-developing country corridors are
--     growing fastest? (UNCTAD 2026 priority theme)
-- ────────────────────────────────────────────────────────────
WITH ss_flows AS (
    SELECT
        tf.reporter_id,
        tf.partner_id,
        cr.country_name   AS reporter_name,
        cp.country_name   AS partner_name,
        tf.flow_year,
        SUM(tf.export_value_mn) AS exports_mn
    FROM  trade_flows tf
    JOIN  countries   cr ON tf.reporter_id = cr.country_id
    JOIN  countries   cp ON tf.partner_id  = cp.country_id
    WHERE cr.income_group IN ('Low','Lower-middle','Upper-middle')
      AND cp.income_group IN ('Low','Lower-middle','Upper-middle')
      AND cr.country_id  <> cp.country_id
    GROUP BY tf.reporter_id, tf.partner_id,
             cr.country_name, cp.country_name, tf.flow_year
),
ranked AS (
    SELECT *,
        FIRST_VALUE(exports_mn) OVER
            (PARTITION BY reporter_id, partner_id ORDER BY flow_year)  AS base_exports_mn,
        LAST_VALUE(exports_mn)  OVER
            (PARTITION BY reporter_id, partner_id
             ORDER BY flow_year
             ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS latest_exports_mn
    FROM ss_flows
)
SELECT DISTINCT
    reporter_name,
    partner_name,
    ROUND(base_exports_mn,   1)  AS exports_base_year_mn,
    ROUND(latest_exports_mn, 1)  AS exports_latest_mn,
    ROUND((latest_exports_mn - base_exports_mn)
          / NULLIF(base_exports_mn,0) * 100, 1) AS cumulative_growth_pct
FROM  ranked
ORDER BY cumulative_growth_pct DESC
LIMIT 10;
 
 
-- ────────────────────────────────────────────────────────────
-- Q4: SUPPLY CHAIN CONCENTRATION INDEX
--     Herfindahl-Hirschman Index (HHI) per product — higher HHI
--     = more concentrated / fragile supply chain
-- ────────────────────────────────────────────────────────────
WITH country_shares AS (
    SELECT
        tf.hs_code,
        p.description,
        p.sector,
        tf.reporter_id,
        SUM(tf.export_value_mn)                          AS country_exports,
        SUM(SUM(tf.export_value_mn))
            OVER (PARTITION BY tf.hs_code)               AS total_exports
    FROM  trade_flows tf
    JOIN  products    p ON tf.hs_code = p.hs_code
    WHERE tf.flow_year = 2025
    GROUP BY tf.hs_code, p.description, p.sector, tf.reporter_id
)
SELECT
    hs_code,
    description,
    sector,
    ROUND(SUM(POWER(country_exports / NULLIF(total_exports,0) * 100, 2)), 0) AS hhi_score,
    CASE
        WHEN SUM(POWER(country_exports/NULLIF(total_exports,0)*100,2)) > 2500 THEN 'Highly concentrated'
        WHEN SUM(POWER(country_exports/NULLIF(total_exports,0)*100,2)) > 1500 THEN 'Moderately concentrated'
        ELSE 'Competitive'
    END                                                                        AS concentration_level
FROM country_shares
GROUP BY hs_code, description, sector
ORDER BY hhi_score DESC;
 
 
-- ────────────────────────────────────────────────────────────
-- Q5: TRADE FINANCE DIGITALISATION TREND
--     Year-on-year shift from traditional LC/DC
--     to digital instruments (blockchain, CBDC)
-- ────────────────────────────────────────────────────────────
SELECT
    YEAR(tf_fin.issue_dt)                          AS year,
    COUNT(*)                                       AS total_transactions,
    SUM(CASE WHEN tf_fin.digital_flag = 1 THEN 1 ELSE 0 END)
                                                   AS digital_transactions,
    ROUND(SUM(CASE WHEN tf_fin.digital_flag=1 THEN 1 ELSE 0 END)
          / COUNT(*) * 100, 1)                     AS digital_share_pct,
    ROUND(SUM(tf_fin.face_value_mn),1)             AS total_financed_mn,
    ROUND(AVG(tf_fin.interest_rate),3)             AS avg_interest_rate_pct,
    GROUP_CONCAT(DISTINCT tf_fin.instrument
                 ORDER BY tf_fin.instrument)       AS instruments_used
FROM  trade_finance tf_fin
GROUP BY YEAR(tf_fin.issue_dt)
ORDER BY year;
 
 
-- ────────────────────────────────────────────────────────────
-- Q6: MACROECONOMIC VULNERABILITY DASHBOARD
--     Countries with deteriorating external balance AND
--     rising inflation — most exposed to a trade shock
-- ────────────────────────────────────────────────────────────
WITH macro_trend AS (
    SELECT
        ei.country_id,
        c.country_name,
        c.income_group,
        ei.indicator_year,
        ei.current_acct_pct,
        ei.cpi_yoy_pct,
        ei.fdi_inflow_bn,
        LAG(ei.current_acct_pct)
            OVER (PARTITION BY ei.country_id ORDER BY ei.indicator_year) AS prev_ca_pct,
        LAG(ei.cpi_yoy_pct)
            OVER (PARTITION BY ei.country_id ORDER BY ei.indicator_year) AS prev_cpi
    FROM  economic_indicators ei
    JOIN  countries            c  ON ei.country_id = c.country_id
    WHERE ei.indicator_quarter = 1
)
SELECT
    country_name,
    income_group,
    indicator_year,
    current_acct_pct,
    ROUND(current_acct_pct - prev_ca_pct, 2)   AS ca_deterioration,
    cpi_yoy_pct,
    ROUND(cpi_yoy_pct - prev_cpi, 2)            AS cpi_acceleration,
    fdi_inflow_bn,
    CASE
        WHEN (current_acct_pct - prev_ca_pct) < -0.5
         AND (cpi_yoy_pct - prev_cpi) > 0       THEN 'HIGH RISK'
        WHEN (current_acct_pct - prev_ca_pct) < 0
          OR (cpi_yoy_pct - prev_cpi) > 0       THEN 'MEDIUM RISK'
        ELSE 'STABLE'
    END AS vulnerability_rating
FROM  macro_trend
WHERE indicator_year = 2025
  AND prev_ca_pct IS NOT NULL
ORDER BY ca_deterioration ASC;
 
 
-- ────────────────────────────────────────────────────────────
-- Q7: REGIONAL TRADE AGREEMENT UTILISATION
--     Which RTA corridors have highest trade value in 2025?
--     Policy relevance: are FTAs actually being used?
-- ────────────────────────────────────────────────────────────
SELECT
    ta.agreement_name,
    ta.agreement_type,
    ta.in_force_dt,
    COUNT(DISTINCT am.country_id)          AS member_count,
    ROUND(SUM(tf.export_value_mn),1)       AS intra_bloc_exports_mn,
    ROUND(AVG(tf.export_value_mn),1)       AS avg_flow_mn,
    COUNT(DISTINCT tf.hs_code)             AS product_diversity
FROM  trade_agreements  ta
JOIN  agreement_members am1 ON am1.agreement_id = ta.agreement_id
JOIN  agreement_members am2 ON am2.agreement_id = ta.agreement_id
                            AND am2.country_id  <> am1.country_id
JOIN  trade_flows       tf  ON tf.reporter_id   = am1.country_id
                            AND tf.partner_id   = am2.country_id
                            AND tf.flow_year    = 2025
JOIN  agreement_members am  ON am.agreement_id  = ta.agreement_id
WHERE ta.status = 'In Force'
GROUP BY ta.agreement_id, ta.agreement_name, ta.agreement_type, ta.in_force_dt
ORDER BY intra_bloc_exports_mn DESC;
 
 
-- ────────────────────────────────────────────────────────────
-- Q8: CRITICAL MINERAL EXPORT CONTROLS RISK
--     Countries that are simultaneously:
--     (a) top exporters of strategic minerals AND
--     (b) under geopolitical tariff pressure
-- ────────────────────────────────────────────────────────────
WITH mineral_exporters AS (
    SELECT
        tf.reporter_id,
        c.country_name,
        SUM(tf.export_value_mn)   AS mineral_exports_mn,
        RANK() OVER (ORDER BY SUM(tf.export_value_mn) DESC) AS export_rank
    FROM  trade_flows tf
    JOIN  products    p ON tf.hs_code = p.hs_code
    JOIN  countries   c ON tf.reporter_id = c.country_id
    WHERE p.strategic_flag = 1
      AND p.sector LIKE '%Mineral%'
      AND tf.flow_year BETWEEN 2023 AND 2025
    GROUP BY tf.reporter_id, c.country_name
),
tariff_targets AS (
    SELECT DISTINCT target_id FROM tariff_events
    WHERE tariff_type IN ('Section 301','Section 232','Anti-dumping','Retaliatory')
)
SELECT
    me.country_name,
    me.export_rank,
    ROUND(me.mineral_exports_mn, 1)       AS strategic_mineral_exports_mn,
    CASE WHEN tt.target_id IS NOT NULL THEN 'YES' ELSE 'NO' END AS under_tariff_pressure,
    c.income_group,
    c.trade_bloc
FROM  mineral_exporters me
JOIN  countries         c  ON me.reporter_id = c.country_id
LEFT JOIN tariff_targets tt ON me.reporter_id = tt.target_id
WHERE me.export_rank <= 8
ORDER BY me.export_rank;
 
 
-- ────────────────────────────────────────────────────────────
-- Q9: TRADE BALANCE ROLLING 4-QUARTER SUM
--     Smoothed trade balance per corridor to remove seasonality
--     (crucial for current-account analysis)
-- ────────────────────────────────────────────────────────────
SELECT
    reporter_id,
    partner_id,
    flow_year,
    flow_quarter,
    ROUND(net_balance_mn, 1)  AS quarterly_balance_mn,
    ROUND(SUM(net_balance_mn) OVER (
        PARTITION BY reporter_id, partner_id
        ORDER BY flow_year, flow_quarter
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    ), 1)                     AS rolling_4q_balance_mn,
    ROUND(AVG(net_balance_mn) OVER (
        PARTITION BY reporter_id, partner_id
        ORDER BY flow_year, flow_quarter
        ROWS BETWEEN 3 PRECEDING AND CURRENT ROW
    ), 1)                     AS rolling_4q_avg_mn
FROM  trade_flows
WHERE reporter_id IN ('CHN','IND','VNM','BRA')
  AND partner_id  = 'USA'
ORDER BY reporter_id, flow_year, flow_quarter;
 
 
-- ────────────────────────────────────────────────────────────
-- Q10: INTEREST RATE SENSITIVITY IN TRADE FINANCE
--      Correlates policy rate hikes with tenor shifts
--      and digital instrument adoption — Fed tightening impact
-- ────────────────────────────────────────────────────────────
SELECT
    YEAR(tf_fin.issue_dt)                           AS year,
    c.country_name                                  AS reporting_country,
    ROUND(ei.policy_rate_pct, 2)                    AS policy_rate_pct,
    ROUND(AVG(tf_fin.tenor_days), 0)                AS avg_tenor_days,
    ROUND(AVG(tf_fin.interest_rate), 3)             AS avg_finance_rate_pct,
    ROUND(AVG(tf_fin.interest_rate)
          - ei.policy_rate_pct, 3)                  AS spread_over_policy,
    SUM(CASE WHEN tf_fin.digital_flag=1 THEN 1 ELSE 0 END)
    / COUNT(*) * 100                                AS digital_share_pct,
    SUM(tf_fin.face_value_mn)                       AS total_financed_mn
FROM  trade_finance       tf_fin
JOIN  trade_flows         tf    ON tf_fin.flow_id       = tf.flow_id
JOIN  countries           c     ON tf.reporter_id       = c.country_id
JOIN  economic_indicators ei    ON ei.country_id        = tf.reporter_id
                                AND ei.indicator_year   = YEAR(tf_fin.issue_dt)
                                AND ei.indicator_quarter = 1
GROUP BY YEAR(tf_fin.issue_dt), c.country_name, ei.policy_rate_pct
ORDER BY c.country_name, year;