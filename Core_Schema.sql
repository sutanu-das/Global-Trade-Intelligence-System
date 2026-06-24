-- ============================================================
-- GLOBAL TRADE INTELLIGENCE SYSTEM (GTIS)
-- Author  : SUTANU DAS
-- Engine  : MySQL 8.0+
-- Theme   : International Trade & Finance Analytics, 2022-2026
-- Context : Tariff wars, supply chain fragmentation, South-South
--           trade expansion, and trade finance digitalisation
-- ============================================================


CREATE DATABASE IF NOT EXISTS gtis
	CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
    
USE gtis;

-- ──────────────────────────────────────────
-- 1. COUNTRIES
--    Master reference: every economy in the system
-- ──────────────────────────────────────────

CREATE TABLE countries (
    country_id      CHAR(3)       NOT NULL,   -- ISO 3166-1 alpha-3
    country_name    VARCHAR(100)  NOT NULL,
    region          VARCHAR(60)   NOT NULL,   -- e.g. 'South Asia', 'East Asia & Pacific'
    income_group    ENUM('Low','Lower-middle','Upper-middle','High') NOT NULL,
    trade_bloc      VARCHAR(80),              -- e.g. 'RCEP', 'EU', 'CPTPP', 'AU'
    gdp_usd_bn      DECIMAL(12,2),            -- latest annual GDP in billion USD
    population_mn   DECIMAL(8,2),
    wto_member      TINYINT(1)    NOT NULL DEFAULT 1,
    created_at      TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (country_id)
);

-- ──────────────────────────────────────────
-- 2. PRODUCTS  (HS Code reference)
--    Tracks which goods are strategic / critical in 2026
-- ──────────────────────────────────────────

-- ──────────────────────────────────────────
-- 2. PRODUCTS  (HS Code reference)
--    Tracks which goods are strategic / critical in 2026
-- ──────────────────────────────────────────
CREATE TABLE products (
    hs_code         VARCHAR(10)   NOT NULL,   -- 6-digit HS harmonised code
    description     VARCHAR(200)  NOT NULL,
    sector          VARCHAR(80)   NOT NULL,   -- e.g. 'Semiconductors', 'Critical Minerals'
    strategic_flag  TINYINT(1)    NOT NULL DEFAULT 0,  -- 1 = critical supply-chain item
    green_tech_flag TINYINT(1)    NOT NULL DEFAULT 0,  -- 1 = green transition relevant
    avg_tariff_2019 DECIMAL(6,3),             -- pre-trade-war baseline (%)
    PRIMARY KEY (hs_code),
    INDEX idx_sector (sector),
    INDEX idx_strategic (strategic_flag)
);


-- ──────────────────────────────────────────
-- 3. TRADE FLOWS
--    Bilateral, quarterly: the heartbeat of GTIS
-- ──────────────────────────────────────────
CREATE TABLE trade_flows (
    flow_id         BIGINT        NOT NULL AUTO_INCREMENT,
    reporter_id     CHAR(3)       NOT NULL,   -- exporting country
    partner_id      CHAR(3)       NOT NULL,
    hs_code         VARCHAR(10)   NOT NULL,
    flow_year       SMALLINT      NOT NULL,
    flow_quarter    TINYINT       NOT NULL CHECK (flow_quarter BETWEEN 1 AND 4),
    export_value_mn DECIMAL(14,3),            -- million USD
    import_value_mn DECIMAL(14,3),
    net_balance_mn  DECIMAL(14,3) GENERATED ALWAYS AS
                    (export_value_mn - import_value_mn) STORED,
    trade_channel   ENUM('Maritime','Air','Rail','Road','Digital') DEFAULT 'Maritime',
    PRIMARY KEY (flow_id),
    FOREIGN KEY (reporter_id) REFERENCES countries(country_id),
    FOREIGN KEY (partner_id)  REFERENCES countries(country_id),
    FOREIGN KEY (hs_code)     REFERENCES products(hs_code),
    INDEX idx_reporter_year   (reporter_id, flow_year),
    INDEX idx_partner_year    (partner_id,  flow_year),
    INDEX idx_hs_year         (hs_code,     flow_year),
    UNIQUE KEY uq_flow        (reporter_id, partner_id, hs_code, flow_year, flow_quarter)
);

-- ──────────────────────────────────────────
-- 4. TARIFF EVENTS
--    Captures the tariff shock timeline (2018-2026)
--    Directly models the US-China trade war & 2025 Section 232 actions
-- ──────────────────────────────────────────
CREATE TABLE tariff_events (
    event_id        INT           NOT NULL AUTO_INCREMENT,
    imposing_id     CHAR(3)       NOT NULL,   -- country imposing the tariff
    target_id       CHAR(3)       NOT NULL,   -- country targeted
    hs_code         VARCHAR(10)   NOT NULL,
    announcement_dt DATE          NOT NULL,
    effective_dt    DATE          NOT NULL,
    tariff_rate_pct DECIMAL(6,3)  NOT NULL,   -- new tariff rate (%)
    tariff_type     ENUM('MFN','Section 301','Section 232','Retaliatory',
                         'Anti-dumping','Countervailing','Carbon Border') NOT NULL,
    policy_rationale VARCHAR(300),
    lifted_dt       DATE,                     -- NULL if still in force
    PRIMARY KEY (event_id),
    FOREIGN KEY (imposing_id) REFERENCES countries(country_id),
    FOREIGN KEY (target_id)   REFERENCES countries(country_id),
    FOREIGN KEY (hs_code)     REFERENCES products(hs_code),
    INDEX idx_imposing_target (imposing_id, target_id),
    INDEX idx_effective_dt    (effective_dt)
);

-- ──────────────────────────────────────────
-- 5. TRADE AGREEMENTS
--    Live FTAs & RTAs: RCEP, CPTPP, CBAM, AfCFTA
-- ──────────────────────────────────────────
CREATE TABLE trade_agreements (
    agreement_id    INT           NOT NULL AUTO_INCREMENT,
    agreement_name  VARCHAR(100)  NOT NULL,
    agreement_type  ENUM('FTA','RTA','CU','PTA','EPA','Framework') NOT NULL,
    signed_dt       DATE,
    in_force_dt     DATE,
    status          ENUM('Signed','In Force','Negotiations','Suspended') NOT NULL DEFAULT 'In Force',
    coverage_note   VARCHAR(300),
    PRIMARY KEY (agreement_id)
);
 
-- Junction: which countries are parties to each agreement
CREATE TABLE agreement_members (
    agreement_id    INT     NOT NULL,
    country_id      CHAR(3) NOT NULL,
    joined_dt       DATE,
    PRIMARY KEY (agreement_id, country_id),
    FOREIGN KEY (agreement_id) REFERENCES trade_agreements(agreement_id),
    FOREIGN KEY (country_id)   REFERENCES countries(country_id)
);

-- ──────────────────────────────────────────
-- 6. SUPPLY CHAIN NODES
--    Models firm-level supply chain fragmentation & nearshoring
-- ──────────────────────────────────────────
CREATE TABLE supply_chain_nodes (
    node_id         INT           NOT NULL AUTO_INCREMENT,
    firm_name       VARCHAR(150)  NOT NULL,
    country_id      CHAR(3)       NOT NULL,
    hs_code         VARCHAR(10)   NOT NULL,   -- primary product manufactured
    tier            TINYINT       NOT NULL CHECK (tier BETWEEN 1 AND 4),
                                              -- 1=OEM, 2=Tier-1 supplier, etc.
    annual_output_mn DECIMAL(12,2),           -- USD million
    relocation_risk ENUM('Low','Medium','High','Relocated') DEFAULT 'Low',
    destination_id  CHAR(3),                  -- if relocated / nearshored, where to?
    year_established SMALLINT,
    PRIMARY KEY (node_id),
    FOREIGN KEY (country_id)    REFERENCES countries(country_id),
    FOREIGN KEY (hs_code)       REFERENCES products(hs_code),
    FOREIGN KEY (destination_id) REFERENCES countries(country_id),
    INDEX idx_country_tier      (country_id, tier),
    INDEX idx_hs_reloc          (hs_code, relocation_risk)
);

-- ──────────────────────────────────────────
-- 7. TRADE FINANCE
--    Letters of Credit, forfaiting, supply-chain finance, fintech rails
--    Models the digitalisation trend (blockchain, CBDCs, smart contracts)
-- ──────────────────────────────────────────
CREATE TABLE trade_finance (
    finance_id      BIGINT        NOT NULL AUTO_INCREMENT,
    flow_id         BIGINT        NOT NULL,   -- links to trade_flows
    instrument      ENUM('Letter of Credit','Documentary Collection',
                         'Open Account','Supply Chain Finance',
                         'Forfaiting','Factoring','CBDC Rail',
                         'Blockchain Smart Contract') NOT NULL,
    issuing_bank    VARCHAR(120),
    face_value_mn   DECIMAL(14,3) NOT NULL,   -- USD million
    tenor_days      SMALLINT,                 -- credit tenor
    interest_rate   DECIMAL(6,4),             -- annualised %
    currency        CHAR(3)       NOT NULL DEFAULT 'USD',
    issue_dt        DATE          NOT NULL,
    maturity_dt     DATE,
    status          ENUM('Issued','Accepted','Discounted','Settled','Defaulted') NOT NULL DEFAULT 'Issued',
    digital_flag    TINYINT(1)    NOT NULL DEFAULT 0,  -- 1 = fintech/digital instrument
    PRIMARY KEY (finance_id),
    FOREIGN KEY (flow_id) REFERENCES trade_flows(flow_id),
    INDEX idx_instrument  (instrument),
    INDEX idx_issue_dt    (issue_dt),
    INDEX idx_digital     (digital_flag)
);

-- ──────────────────────────────────────────
-- 8. ECONOMIC INDICATORS
--    Macro context: FX, inflation, current account, FDI
-- ──────────────────────────────────────────
CREATE TABLE economic_indicators (
    indicator_id    BIGINT        NOT NULL AUTO_INCREMENT,
    country_id      CHAR(3)       NOT NULL,
    indicator_year  SMALLINT      NOT NULL,
    indicator_quarter TINYINT     CHECK (indicator_quarter BETWEEN 1 AND 4),
    fx_usd_rate     DECIMAL(12,6),            -- local currency per USD
    cpi_yoy_pct     DECIMAL(6,3),             -- CPI inflation YoY
    current_acct_pct DECIMAL(6,3),            -- Current account % of GDP
    fdi_inflow_bn   DECIMAL(10,3),            -- FDI inflows, USD billion
    policy_rate_pct DECIMAL(6,3),             -- Central bank policy rate %
    export_growth_pct DECIMAL(6,3),           -- YoY export volume growth %
    PRIMARY KEY (indicator_id),
    FOREIGN KEY (country_id) REFERENCES countries(country_id),
    UNIQUE KEY uq_indicator  (country_id, indicator_year, indicator_quarter),
    INDEX idx_country_year   (country_id, indicator_year)
);