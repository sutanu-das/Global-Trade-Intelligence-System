-- ============================================================
-- GTIS VIEWS & STORED PROCEDURES
-- Reusable analytics objects — shows database design maturity
-- ============================================================

USE gtis;

-- ──────────────────────────────────────────
-- VIEW 1: vw_trade_overview
--   One-stop denormalised view for BI / dashboards
-- ──────────────────────────────────────────
CREATE OR REPLACE VIEW vw_trade_overview AS
SELECT
    tf.flow_id,
    tf.flow_year,
    tf.flow_quarter,
    cr.country_name        AS reporter_name,
    cr.region              AS reporter_region,
    cr.income_group        AS reporter_income,
    cp.country_name        AS partner_name,
    cp.region              AS partner_region,
    p.hs_code,
    p.description          AS product_desc,
    p.sector,
    p.strategic_flag,
    p.green_tech_flag,
    tf.export_value_mn,
    tf.import_value_mn,
    tf.net_balance_mn,
    tf.trade_channel
FROM  trade_flows tf
JOIN  countries   cr ON tf.reporter_id = cr.country_id
JOIN  countries   cp ON tf.partner_id  = cp.country_id
JOIN  products    p  ON tf.hs_code     = p.hs_code;


-- ──────────────────────────────────────────
-- VIEW 2: vw_active_tariffs
--   All tariffs still in force with full context
-- ──────────────────────────────────────────
CREATE OR REPLACE VIEW vw_active_tariffs AS
SELECT
    te.event_id,
    ci.country_name   AS imposing_country,
    ci.region         AS imposing_region,
    ct.country_name   AS target_country,
    ct.income_group   AS target_income,
    p.description     AS product,
    p.sector,
    te.tariff_type,
    te.tariff_rate_pct,
    p.avg_tariff_2019 AS pre_war_rate_pct,
    ROUND(te.tariff_rate_pct - p.avg_tariff_2019, 2) AS tariff_hike_pct,
    te.effective_dt,
    DATEDIFF(CURDATE(), te.effective_dt)              AS days_in_force
FROM  tariff_events te
JOIN  countries     ci ON te.imposing_id = ci.country_id
JOIN  countries     ct ON te.target_id   = ct.country_id
JOIN  products      p  ON te.hs_code     = p.hs_code
WHERE te.lifted_dt IS NULL;


-- ──────────────────────────────────────────
-- VIEW 3: vw_supply_chain_risk
--   Aggregated risk profile per product-country node
-- ──────────────────────────────────────────
CREATE OR REPLACE VIEW vw_supply_chain_risk AS
SELECT
    p.sector,
    p.description,
    scn.country_id,
    c.country_name,
    c.region,
    COUNT(*)                                AS node_count,
    SUM(scn.annual_output_mn)               AS total_output_mn,
    SUM(CASE WHEN scn.relocation_risk IN ('High','Relocated') THEN 1 ELSE 0 END)
                                            AS high_risk_nodes,
    ROUND(SUM(CASE WHEN scn.relocation_risk IN ('High','Relocated') THEN 1 ELSE 0 END)
          / COUNT(*) * 100, 1)              AS pct_at_risk
FROM  supply_chain_nodes scn
JOIN  products            p  ON scn.hs_code    = p.hs_code
JOIN  countries           c  ON scn.country_id = c.country_id
GROUP BY p.sector, p.description, scn.country_id, c.country_name, c.region;


-- ──────────────────────────────────────────
-- STORED PROCEDURE 1: sp_bilateral_scorecard
--   Pass two country codes → full trade relationship report
-- ──────────────────────────────────────────
DROP PROCEDURE IF EXISTS sp_bilateral_scorecard;

DELIMITER $$
CREATE PROCEDURE sp_bilateral_scorecard (
    IN  p_country_a CHAR(3),
    IN  p_country_b CHAR(3)
)
BEGIN
    -- 1. Trade flow summary (last 3 years)
    SELECT 'TRADE FLOWS' AS section;
    SELECT
        flow_year,
        SUM(export_value_mn)   AS a_to_b_exports_mn,
        SUM(import_value_mn)   AS a_from_b_imports_mn,
        SUM(net_balance_mn)    AS net_balance_mn
    FROM  trade_flows
    WHERE reporter_id = p_country_a AND partner_id = p_country_b
      AND flow_year  >= YEAR(CURDATE()) - 3
    GROUP BY flow_year
    ORDER BY flow_year;

    -- 2. Active tariffs between the pair
    SELECT 'ACTIVE TARIFFS' AS section;
    SELECT imposing_country, target_country, product,
           tariff_type, tariff_rate_pct, tariff_hike_pct, days_in_force
    FROM  vw_active_tariffs
    WHERE (imposing_country = (SELECT country_name FROM countries WHERE country_id=p_country_a)
           AND target_country = (SELECT country_name FROM countries WHERE country_id=p_country_b))
       OR (imposing_country = (SELECT country_name FROM countries WHERE country_id=p_country_b)
           AND target_country = (SELECT country_name FROM countries WHERE country_id=p_country_a));

    -- 3. Shared trade agreements
    SELECT 'SHARED TRADE AGREEMENTS' AS section;
    SELECT ta.agreement_name, ta.agreement_type, ta.in_force_dt
    FROM  trade_agreements  ta
    JOIN  agreement_members am1 ON am1.agreement_id = ta.agreement_id AND am1.country_id = p_country_a
    JOIN  agreement_members am2 ON am2.agreement_id = ta.agreement_id AND am2.country_id = p_country_b
    WHERE ta.status = 'In Force';

    -- 4. Macro comparison (latest year)
    SELECT 'MACROECONOMIC SNAPSHOT' AS section;
    SELECT
        c.country_name,
        ei.indicator_year,
        ei.cpi_yoy_pct,
        ei.current_acct_pct,
        ei.policy_rate_pct,
        ei.export_growth_pct
    FROM  economic_indicators ei
    JOIN  countries           c  ON ei.country_id = c.country_id
    WHERE ei.country_id IN (p_country_a, p_country_b)
      AND ei.indicator_year = (SELECT MAX(indicator_year) FROM economic_indicators)
      AND ei.indicator_quarter = 1
    ORDER BY c.country_name;
END$$
DELIMITER ;


-- ──────────────────────────────────────────
-- STORED PROCEDURE 2: sp_sector_trade_dashboard
--   Full sector dashboard: top exporters, tariff exposure, finance
-- ──────────────────────────────────────────
DROP PROCEDURE IF EXISTS sp_sector_trade_dashboard;

DELIMITER $$
CREATE PROCEDURE sp_sector_trade_dashboard (
    IN  p_sector   VARCHAR(80),
    IN  p_year     SMALLINT
)
BEGIN
    -- Top 5 exporters in this sector/year
    SELECT 'TOP EXPORTERS' AS section;
    SELECT
        c.country_name,
        ROUND(SUM(tf.export_value_mn),1)  AS exports_mn,
        COUNT(DISTINCT tf.hs_code)        AS product_count,
        RANK() OVER (ORDER BY SUM(tf.export_value_mn) DESC) AS rank_pos
    FROM  trade_flows tf
    JOIN  products    p  ON tf.hs_code     = p.hs_code
    JOIN  countries   c  ON tf.reporter_id = c.country_id
    WHERE p.sector    = p_sector
      AND tf.flow_year = p_year
    GROUP BY c.country_name
    ORDER BY exports_mn DESC
    LIMIT 5;

    -- Tariff burden on this sector
    SELECT 'TARIFF BURDEN' AS section;
    SELECT
        target_country,
        AVG(tariff_rate_pct)     AS avg_tariff_pct,
        AVG(tariff_hike_pct)     AS avg_hike_vs_2019,
        COUNT(*)                 AS tariff_lines
    FROM  vw_active_tariffs
    WHERE sector = p_sector
    GROUP BY target_country
    ORDER BY avg_tariff_pct DESC;

    -- Trade finance instruments for this sector
    SELECT 'TRADE FINANCE MIX' AS section;
    SELECT
        tf_fin.instrument,
        COUNT(*)                              AS transactions,
        ROUND(SUM(tf_fin.face_value_mn),1)   AS total_mn,
        ROUND(AVG(tf_fin.interest_rate),3)   AS avg_rate_pct,
        SUM(tf_fin.digital_flag)             AS digital_count
    FROM  trade_finance tf_fin
    JOIN  trade_flows   tf   ON tf_fin.flow_id = tf.flow_id
    JOIN  products      p    ON tf.hs_code     = p.hs_code
    WHERE p.sector            = p_sector
      AND YEAR(tf_fin.issue_dt) = p_year
    GROUP BY tf_fin.instrument
    ORDER BY total_mn DESC;
END$$
DELIMITER ;


-- ──────────────────────────────────────────
-- USAGE EXAMPLES (run these to see results)
-- ──────────────────────────────────────────

-- Bilateral USA-China scorecard:
   CALL sp_bilateral_scorecard('USA', 'CHN');

-- Semiconductor sector dashboard for 2024:
   CALL sp_sector_trade_dashboard('Semiconductors', 2024);

-- Active tariffs view:
  SELECT * FROM vw_active_tariffs ORDER BY tariff_hike_pct DESC;

-- Supply chain risk:
	SELECT * FROM vw_supply_chain_risk WHERE pct_at_risk > 0 ORDER BY pct_at_risk DESC;