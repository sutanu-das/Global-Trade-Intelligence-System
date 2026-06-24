-- ============================================================
-- GTIS SEED DATA
-- Realistic 2022-2026 data reflecting actual global trade events
-- ============================================================

USE gtis;

-- ──────────────────────────────────────────
-- COUNTRIES (20 major trading economies)
-- ──────────────────────────────────────────
INSERT INTO countries (country_id, country_name, region, income_group, trade_bloc, gdp_usd_bn, population_mn, wto_member) VALUES
('USA', 'United States',        'North America',         'High',           'USMCA',              27360.00,  335.0, 1),
('CHN', 'China',                'East Asia & Pacific',   'Upper-middle',   'RCEP',               17700.00, 1410.0, 1),
('DEU', 'Germany',              'Europe & Central Asia', 'High',           'EU',                  4460.00,   84.0, 1),
('JPN', 'Japan',                'East Asia & Pacific',   'High',           'CPTPP',               4230.00,  125.0, 1),
('IND', 'India',                'South Asia',            'Lower-middle',   NULL,                  3730.00, 1430.0, 1),
('GBR', 'United Kingdom',       'Europe & Central Asia', 'High',           NULL,                  3090.00,   67.0, 1),
('FRA', 'France',               'Europe & Central Asia', 'High',           'EU',                  3030.00,   68.0, 1),
('KOR', 'South Korea',          'East Asia & Pacific',   'High',           'RCEP,CPTPP',          1710.00,   52.0, 1),
('VNM', 'Vietnam',              'East Asia & Pacific',   'Lower-middle',   'RCEP,CPTPP',           430.00,   98.0, 1),
('MEX', 'Mexico',               'Latin America',         'Upper-middle',   'USMCA',               1320.00,  128.0, 1),
('BRA', 'Brazil',               'Latin America',         'Upper-middle',   'Mercosur',            2080.00,  215.0, 1),
('IDN', 'Indonesia',            'East Asia & Pacific',   'Lower-middle',   'RCEP',                1370.00,  277.0, 1),
('SAU', 'Saudi Arabia',         'Middle East & N. Africa','High',          'GCC',                 1060.00,   36.0, 1),
('NGA', 'Nigeria',              'Sub-Saharan Africa',    'Lower-middle',   'AfCFTA',               477.00,  223.0, 1),
('ZAF', 'South Africa',         'Sub-Saharan Africa',    'Upper-middle',   'AfCFTA',               405.00,   60.0, 1),
('AUS', 'Australia',            'East Asia & Pacific',   'High',           'CPTPP,RCEP',          1690.00,   26.0, 1),
('CAN', 'Canada',               'North America',         'High',           'USMCA,CPTPP',         2140.00,   40.0, 1),
('MYS', 'Malaysia',             'East Asia & Pacific',   'Upper-middle',   'RCEP,CPTPP',           430.00,   33.0, 1),
('THA', 'Thailand',             'East Asia & Pacific',   'Upper-middle',   'RCEP',                 530.00,   72.0, 1),
('POL', 'Poland',               'Europe & Central Asia', 'High',           'EU',                   750.00,   38.0, 1);


-- ──────────────────────────────────────────
-- PRODUCTS (HS codes — real 6-digit codes)
-- ──────────────────────────────────────────
INSERT INTO products (hs_code, description, sector, strategic_flag, green_tech_flag, avg_tariff_2019) VALUES
('854231', 'Processors and controllers (semiconductors)',  'Semiconductors',       1, 0,  0.000),
('854239', 'Other electronic integrated circuits',        'Semiconductors',       1, 0,  0.000),
('260111', 'Iron ores and concentrates, non-agglomerated','Critical Minerals',    1, 0,  0.000),
('260300', 'Copper ores and concentrates',               'Critical Minerals',    1, 1,  0.000),
('280459', 'Rare-earth metals',                          'Critical Minerals',    1, 1,  0.000),
('870380', 'Electric passenger vehicles',                'Electric Vehicles',    1, 1,  2.500),
('850760', 'Lithium-ion batteries',                      'Energy Storage',       1, 1,  0.000),
('847170', 'Storage units for computers',                'Technology Hardware',  0, 0,  0.000),
('271011', 'Light petroleum oils',                       'Energy',               0, 0,  5.000),
('100190', 'Wheat and meslin',                           'Agriculture',          0, 0,  8.500),
('120100', 'Soya beans',                                 'Agriculture',          0, 0,  3.000),
('392690', 'Plastics articles (other)',                  'Manufacturing',        0, 0,  6.500),
('720299', 'Ferro-alloys (other)',                       'Critical Minerals',    1, 0,  2.500),
('840731', 'Piston engines <50cc (machinery)',           'Manufacturing',        0, 0,  2.500),
('300490', 'Medicaments (mixed) retail packs',           'Pharmaceuticals',      1, 0,  0.000),
('880330', 'Parts for aircraft',                         'Aerospace',            0, 0,  0.000),
('560811', 'Knotted netting of synthetic fibres',        'Textiles',             0, 0, 12.000),
('220421', 'Wine in containers ≤2L',                    'Agriculture',          0, 0,  5.500),
('711011', 'Platinum, unwrought',                        'Critical Minerals',    1, 0,  0.000),
('382499', 'Chemical products (other)',                  'Chemicals',            0, 0,  3.500);

-- ──────────────────────────────────────────
-- TRADE AGREEMENTS
-- ──────────────────────────────────────────
INSERT INTO trade_agreements (agreement_name, agreement_type, signed_dt, in_force_dt, status, coverage_note) VALUES
('Regional Comprehensive Economic Partnership (RCEP)', 'RTA', '2020-11-15', '2022-01-01', 'In Force',
 '15 Asia-Pacific nations; largest trade bloc by GDP & population'),
('Comprehensive & Progressive Agreement for Trans-Pacific Partnership', 'FTA', '2018-03-08', '2018-12-30', 'In Force',
 '12 members including UK from 2023; covers 500M people'),
('United States-Mexico-Canada Agreement (USMCA)', 'FTA', '2018-11-30', '2020-07-01', 'In Force',
 'Replaced NAFTA; stricter rules of origin for autos & digital trade'),
('EU-Mercosur Association Agreement', 'FTA', '2023-12-06', NULL, 'Signed',
 'Long-delayed deal covering €100bn annual trade; not yet ratified'),
('African Continental Free Trade Area (AfCFTA)', 'RTA', '2018-03-21', '2021-01-01', 'In Force',
 '54 AU member states; aims to create single African market'),
('EU Carbon Border Adjustment Mechanism (CBAM)', 'Framework', '2023-05-16', '2026-01-01', 'In Force',
 'Carbon price on imports of steel, cement, aluminium, fertilisers, H2');
 
-- Members: RCEP
INSERT INTO agreement_members (agreement_id, country_id, joined_dt) VALUES
(1,'CHN','2022-01-01'),(1,'JPN','2022-01-01'),(1,'KOR','2022-01-01'),
(1,'VNM','2022-01-01'),(1,'IDN','2022-01-01'),(1,'AUS','2022-01-01'),
(1,'MYS','2022-01-01'),(1,'THA','2022-01-01');
 
-- Members: CPTPP
INSERT INTO agreement_members (agreement_id, country_id, joined_dt) VALUES
(2,'JPN','2018-12-30'),(2,'CAN','2018-12-30'),(2,'AUS','2018-12-30'),
(2,'MYS','2022-11-29'),(2,'KOR','2024-04-01'),(2,'GBR','2023-07-16');
 
-- Members: USMCA
INSERT INTO agreement_members (agreement_id, country_id, joined_dt) VALUES
(3,'USA','2020-07-01'),(3,'MEX','2020-07-01'),(3,'CAN','2020-07-01');
 
 -- ──────────────────────────────────────────
-- TARIFF EVENTS (real policy history)
-- ──────────────────────────────────────────
INSERT INTO tariff_events (imposing_id, target_id, hs_code, announcement_dt, effective_dt, tariff_rate_pct, tariff_type, policy_rationale, lifted_dt) VALUES
-- US Section 301 on Chinese semiconductors
('USA','CHN','854231','2018-06-15','2018-07-06', 25.000,'Section 301',
 'Technology transfer & IP concerns under USTR investigation', NULL),
-- US on Chinese EVs (Biden 2024, maintained 2025-26)
('USA','CHN','870380','2024-05-14','2024-08-01',100.000,'Section 301',
 'Chinese EV overcapacity threatening US EV industry; national security', NULL),
-- EU Carbon Border tariff on steel from non-CBAM countries
('DEU','CHN','720299','2026-01-01','2026-01-01', 18.500,'Carbon Border',
 'EU CBAM fully operational Jan 2026; equalises carbon cost on imports', NULL),
-- US Section 232 on semiconductors equipment
('USA','CHN','854239','2025-09-01','2025-10-01', 50.000,'Section 232',
 'National security; semiconductor supply chain resilience', NULL),
-- China retaliatory tariff on US agriculture
('CHN','USA','120100','2018-08-03','2018-08-23', 25.000,'Retaliatory',
 'Retaliation for Section 301 tariffs; soya beans targeted', NULL),
-- China retaliatory on wheat
('CHN','USA','100190','2018-08-03','2018-08-23', 25.000,'Retaliatory',
 'Part of the same retaliatory package targeting US farm exports', NULL),
-- India anti-dumping on Chinese steel
('IND','CHN','720299','2022-09-01','2022-10-01', 15.000,'Anti-dumping',
 'Indian steel industry complaint of dumping below cost of production', NULL),
-- US lithium battery tariff (green tech exception partial)
('USA','CHN','850760','2024-05-14','2024-08-01', 25.000,'Section 301',
 'Raised from 7.5%; Chinese battery overcapacity & dumping concerns', NULL);
 
 
 -- ──────────────────────────────────────────
-- TRADE FLOWS (bilateral quarterly, 2022-2025)
-- ──────────────────────────────────────────
INSERT INTO trade_flows (reporter_id, partner_id, hs_code, flow_year, flow_quarter, export_value_mn, import_value_mn, trade_channel) VALUES
-- USA ↔ China: semiconductors
('USA','CHN','854231',2022,1, 890.20, 4230.50,'Maritime'),
('USA','CHN','854231',2022,2, 810.40, 3980.30,'Maritime'),
('USA','CHN','854231',2023,1, 620.10, 3450.20,'Maritime'),
('USA','CHN','854231',2023,2, 540.80, 3210.70,'Maritime'),
('USA','CHN','854231',2024,1, 390.50, 2870.40,'Maritime'),
('USA','CHN','854231',2024,2, 310.90, 2540.60,'Maritime'),
('USA','CHN','854231',2025,1, 210.30, 1980.20,'Maritime'),
-- Vietnam picking up semiconductor assembly (China+1 strategy)
('VNM','USA','854231',2022,1,1240.50,  320.10,'Maritime'),
('VNM','USA','854231',2023,1,2180.70,  410.30,'Maritime'),
('VNM','USA','854231',2024,1,3540.20,  490.50,'Maritime'),
('VNM','USA','854231',2025,1,5120.40,  580.70,'Maritime'),
-- China soya beans from Brazil (replacing US after tariffs)
('BRA','CHN','120100',2022,1,4800.30,   80.20,'Maritime'),
('BRA','CHN','120100',2023,1,5900.40,   90.10,'Maritime'),
('BRA','CHN','120100',2024,1,7200.50,   95.30,'Maritime'),
('BRA','CHN','120100',2025,1,8800.60,   98.40,'Maritime'),
-- India ↔ Russia (energy, bypassing sanctions)
('IND','RUS','271011',2022,1,  420.10,3200.50,'Maritime'),
('IND','RUS','271011',2023,1,  380.20,5400.30,'Maritime'),
('IND','RUS','271011',2024,1,  310.40,6800.60,'Maritime'),
-- China EV exports (pre and post tariff)
('CHN','DEU','870380',2022,1, 980.50,  340.20,'Maritime'),
('CHN','DEU','870380',2023,1,2340.70,  320.40,'Maritime'),
('CHN','DEU','870380',2024,1,3100.40,  295.10,'Maritime'),
('CHN','DEU','870380',2025,1,1890.30,  280.80,'Maritime'),  -- CBAM impact
-- South Korea semiconductors to USA
('KOR','USA','854231',2022,1,8200.30, 1230.50,'Maritime'),
('KOR','USA','854231',2023,1,8900.40, 1310.40,'Maritime'),
('KOR','USA','854231',2024,1,9800.60, 1420.30,'Maritime'),
('KOR','USA','854231',2025,1,11200.80,1530.20,'Maritime'),
-- South Africa platinum to EU
('ZAF','DEU','711011',2022,1,1200.40,   45.20,'Maritime'),
('ZAF','DEU','711011',2023,1,1350.60,   52.10,'Maritime'),
('ZAF','DEU','711011',2024,1,1480.30,   49.80,'Maritime'),
-- India pharma to USA
('IND','USA','300490',2022,1,3400.20,  280.50,'Air'),
('IND','USA','300490',2023,1,3900.40,  310.30,'Air'),
('IND','USA','300490',2024,1,4500.60,  340.20,'Air'),
('IND','USA','300490',2025,1,5200.80,  360.10,'Air'),
-- Australia lithium to China
('AUS','CHN','280459',2022,1,2100.30,   30.10,'Maritime'),
('AUS','CHN','280459',2023,1,1980.50,   28.40,'Maritime'),
('AUS','CHN','280459',2024,1,1740.20,   25.60,'Maritime'),  -- price drop
('AUS','CHN','280459',2025,1,1520.80,   22.30,'Maritime'),
-- Nigeria oil to China (South-South expansion)
('NGA','CHN','271011',2023,1,1200.50,  420.30,'Maritime'),
('NGA','CHN','271011',2024,1,1680.40,  480.20,'Maritime'),
('NGA','CHN','271011',2025,1,2100.60,  520.40,'Maritime'),
-- Mexico to USA (nearshoring boom in electronics)
('MEX','USA','854239',2022,1,3200.50,  810.30,'Road'),
('MEX','USA','854239',2023,1,4100.60,  890.20,'Road'),
('MEX','USA','854239',2024,1,5800.40,  940.50,'Road'),
('MEX','USA','854239',2025,1,7200.80,  980.30,'Road');
 
-- Patch for missing ISO code (Russia for energy flows)
INSERT INTO countries
(country_id, country_name, region, income_group, trade_bloc, gdp_usd_bn, population_mn, wto_member) VALUES
('RUS', 'Russia', 'Europe & Central Asia', 'Upper-middle','EAEU', 2200.00, 144.00, 1)
ON DUPLICATE KEY UPDATE country_name = country_name;

-- ──────────────────────────────────────────
-- SUPPLY CHAIN NODES
-- ──────────────────────────────────────────
INSERT INTO supply_chain_nodes (firm_name, country_id, hs_code, tier, annual_output_mn, relocation_risk, destination_id, year_established) VALUES
('TSMC Fab 18 (Tainan)',           'CHN', '854231', 1,  82000.00, 'Low',       NULL,  2020),
('Samsung Foundry Pyeongtaek',     'KOR', '854231', 1,  45000.00, 'Low',       NULL,  2019),
('Intel Fab 34 (Leixlip Ireland)', 'DEU', '854231', 1,  12000.00, 'Low',       NULL,  2023),
('Foxconn Vietnam Complex',        'VNM', '854239', 2,  28000.00, 'Low',       NULL,  2021),
('Samsung Vietnam (SDV)',          'VNM', '854239', 2,  19000.00, 'Low',       NULL,  2014),
('Wistron India (Karnataka)',      'IND', '854239', 2,   4800.00, 'Low',       NULL,  2020),
('BYD Shenzhen EV Plant',         'CHN', '870380', 1,  34000.00, 'Medium',    'VNM', 2008),
('CATL Ningde (Batteries)',        'CHN', '850760', 1,  48000.00, 'Medium',    'HUN', 2012),
('POSCO Pohang (Steel)',           'KOR', '720299', 1,  21000.00, 'Low',       NULL,  1970),
('CNOOC Offshore Nigeria',        'NGA', '271011', 1,   6800.00, 'Low',       NULL,  2006),
('Vale Carajás (Iron Ore)',        'BRA', '260111', 1,  18000.00, 'Low',       NULL,  1985),
('Pilbara Minerals (Li)',          'AUS', '280459', 1,   2400.00, 'Low',       NULL,  2016),
('Nikon Precision Thailand',       'THA', '854239', 2,   3100.00, 'Low',       NULL,  1991),
('Pfizer India (API)',             'IND', '300490', 2,   5200.00, 'Low',       NULL,  2004),
('CEVA Logistics Mexico City',     'MEX', '854239', 3,   1800.00, 'Low',       NULL,  2018);
 
-- Missing country for CATL relocation flag
INSERT INTO countries
(country_id, country_name, region, income_group, trade_bloc,
 gdp_usd_bn, population_mn, wto_member)
VALUES
('HUN',
 'Hungary',
 'Europe & Central Asia',
 'High',
 'EU',
 220.00,
 9.6,
 1)
ON DUPLICATE KEY UPDATE country_name = country_name;

-- ──────────────────────────────────────────
-- ECONOMIC INDICATORS (2022-2025)
-- ──────────────────────────────────────────
INSERT INTO economic_indicators (country_id, indicator_year, indicator_quarter, fx_usd_rate, cpi_yoy_pct, current_acct_pct, fdi_inflow_bn, policy_rate_pct, export_growth_pct) VALUES
('USA',2022,1, 1.0000,  8.50,  -3.60,  388.00, 0.500,  18.40),
('USA',2023,1, 1.0000,  6.00,  -3.10,  312.00, 5.000,  -5.20),
('USA',2024,1, 1.0000,  3.40,  -3.40,  341.00, 5.500,   3.80),
('USA',2025,1, 1.0000,  2.70,  -3.80,  298.00, 4.750,   1.20),
('CHN',2022,1, 6.3700,  2.10,   2.40,  180.00, 3.700,  14.80),
('CHN',2023,1, 6.9200,  0.20,   1.30,  163.00, 3.450,  -4.40),
('CHN',2024,1, 7.1500,  0.10,   1.80,  138.00, 3.350,  -2.10),
('CHN',2025,1, 7.2800, -0.10,   2.20,  120.00, 3.100,   1.40),
('IND',2022,1,76.1800,  7.80,  -2.00,   84.00, 4.000,  19.60),
('IND',2023,1,82.5700,  5.70,  -1.90,   71.00, 6.500,   5.40),
('IND',2024,1,83.9400,  4.80,  -1.40,   79.00, 6.500,   4.80),
('IND',2025,1,85.3200,  4.20,  -1.20,   86.00, 6.250,   8.40),
('VNM',2022,1,23180.00, 4.30,   0.80,   22.40, 4.500,  15.80),
('VNM',2023,1,24060.00, 3.30,   5.30,   18.46, 4.000,  -4.60),
('VNM',2024,1,25280.00, 3.60,   4.20,   21.50, 4.500,   7.20),
('VNM',2025,1,25980.00, 3.20,   5.80,   24.80, 4.250,  14.20),
('DEU',2022,1, 0.9200,  8.70,   4.10,   34.60, 0.000,  14.20),
('DEU',2023,1, 0.9220,  5.90,   1.70,   22.40, 4.500,  -1.80),
('DEU',2024,1, 0.9300,  2.20,   2.60,   19.80, 4.250,   0.40),
('DEU',2025,1, 0.9540,  2.10,   3.20,   23.40, 3.500,   1.90),
('BRA',2022,1, 5.1800, 11.90,   0.70,   91.50,11.750,  19.40),
('BRA',2023,1, 4.9300,  5.20,   1.60,   65.20,11.750,   9.20),
('BRA',2024,1, 5.0400,  4.50,   1.20,   72.40,10.500,   6.80),
('BRA',2025,1, 5.7900,  5.10,   0.90,   68.30,12.250,   8.40);


-- ──────────────────────────────────────────
-- TRADE FINANCE
-- ──────────────────────────────────────────
INSERT INTO trade_finance (flow_id, instrument, issuing_bank, face_value_mn, tenor_days, interest_rate, currency, issue_dt, maturity_dt, status, digital_flag)
SELECT
    f.flow_id,
    CASE
        WHEN f.export_value_mn > 5000 THEN 'Letter of Credit'
        WHEN f.trade_channel = 'Air'  THEN 'Open Account'
        WHEN f.flow_year >= 2024      THEN 'Blockchain Smart Contract'
        ELSE 'Documentary Collection'
    END,
    CASE
        WHEN f.reporter_id = 'USA' THEN 'JPMorgan Chase'
        WHEN f.reporter_id = 'CHN' THEN 'Bank of China'
        WHEN f.reporter_id = 'DEU' THEN 'Deutsche Bank'
        WHEN f.reporter_id = 'IND' THEN 'State Bank of India'
        WHEN f.reporter_id = 'KOR' THEN 'Korea Eximbank'
        WHEN f.reporter_id = 'VNM' THEN 'Vietcombank'
        WHEN f.reporter_id = 'BRA' THEN 'Banco do Brasil'
        WHEN f.reporter_id = 'AUS' THEN 'ANZ Bank'
        ELSE 'Standard Chartered'
    END,
    ROUND(f.export_value_mn * 0.85, 2),  -- 85% financing ratio
    CASE WHEN f.trade_channel = 'Air' THEN 30 ELSE 90 END,
    CASE
        WHEN f.flow_year = 2022 THEN 1.8000
        WHEN f.flow_year = 2023 THEN 4.5000
        WHEN f.flow_year = 2024 THEN 5.2000
        ELSE 4.9000
    END,
    'USD',
    MAKEDATE(f.flow_year, f.flow_quarter * 90 - 89),
    DATE_ADD(MAKEDATE(f.flow_year, f.flow_quarter * 90 - 89),
             INTERVAL CASE WHEN f.trade_channel='Air' THEN 30 ELSE 90 END DAY),
    'Settled',
    CASE WHEN f.flow_year >= 2024 THEN 1 ELSE 0 END
FROM trade_flows f
WHERE f.export_value_mn > 0;
 
 
 SELECT * FROM countries;
 SELECT * FROM products;
 SELECT * FROM trade_flows;
 SELECT * FROM tariff_events;
 SELECT * FROM trade_agreements;
 SELECT * FROM agreement_members;
 SELECT * FROM supply_chain_nodes;
 SELECT * FROM trade_finance;
 SELECT * FROM economic_indicators;
 
 
