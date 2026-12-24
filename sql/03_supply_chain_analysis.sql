-- ============================================================
-- Supply Chain Optimization Analytics Project
-- File: 03_supply_chain_analysis.sql
-- Database: PostgreSQL
-- Purpose: Analyze the optimized shipment plan exported from Python.
--
-- Prerequisites:
--   1. Run 01_schema.sql.
--   2. Import the four project CSV files using 02_data_import.sql.
--   3. Execute these read-only analysis queries in pgAdmin 4.
--
-- Notes:
--   Transportation costs are model cost units; no currency is assumed.
--   Warehouse capacity is a maximum, not a required shipment amount.
--   The dataset is a modeled scenario, not evidence of realized savings.
-- ============================================================

-- 01. Data quality and record-count checks
SELECT 'warehouse' AS table_name, COUNT(*) AS row_count FROM warehouse
UNION ALL
SELECT 'market', COUNT(*) FROM market
UNION ALL
SELECT 'transportation_cost', COUNT(*) FROM transportation_cost
UNION ALL
SELECT 'shipment', COUNT(*) FROM shipment
ORDER BY table_name;
-- Expected: warehouse=3, market=7, transportation_cost=21, shipment=21.

-- 02. Network summary: supply capacity, demand, and shipped units
SELECT
    (SELECT SUM(capacity) FROM warehouse) AS total_capacity,
    (SELECT SUM(demand) FROM market) AS total_demand,
    (SELECT SUM(units_shipped) FROM shipment) AS total_units_shipped,
    ROUND(100.0 * (SELECT SUM(units_shipped) FROM shipment)
          / NULLIF((SELECT SUM(demand) FROM market), 0), 2) AS demand_fulfillment_pct,
    (SELECT SUM(capacity) FROM warehouse)
      - (SELECT SUM(units_shipped) FROM shipment) AS unused_capacity;
-- Expected: 2100 capacity, 1320 demand, 1320 shipped, 100.00%, 780 unused.

-- 03. Warehouse utilization and remaining capacity
SELECT
    w.warehouse_id,
    w.capacity,
    COALESCE(SUM(s.units_shipped), 0) AS total_units_shipped,
    w.capacity - COALESCE(SUM(s.units_shipped), 0) AS remaining_capacity,
    ROUND(100.0 * COALESCE(SUM(s.units_shipped), 0)
          / NULLIF(w.capacity, 0), 2) AS utilization_pct
FROM warehouse AS w
LEFT JOIN shipment AS s
    ON s.warehouse_id = w.warehouse_id
GROUP BY w.warehouse_id, w.capacity
ORDER BY w.warehouse_id;
-- Expected: W1=350/700 (50.00%), W2=370/800 (46.25%), W3=600/600 (100.00%).

-- 04. Demand fulfillment by market
SELECT
    m.market_id,
    m.demand,
    COALESCE(SUM(s.units_shipped), 0) AS total_units_received,
    m.demand - COALESCE(SUM(s.units_shipped), 0) AS unmet_demand,
    ROUND(100.0 * COALESCE(SUM(s.units_shipped), 0)
          / NULLIF(m.demand, 0), 2) AS fulfillment_pct
FROM market AS m
LEFT JOIN shipment AS s
    ON s.market_id = m.market_id
GROUP BY m.market_id, m.demand
ORDER BY m.market_id;
-- Expected: all seven markets fulfilled at 100%.

-- 05. Total optimized transportation cost
SELECT
    SUM(s.units_shipped * tc.cost_per_unit) AS total_transportation_cost,
    ROUND(SUM(s.units_shipped * tc.cost_per_unit)
          / NULLIF(SUM(s.units_shipped), 0), 2) AS weighted_avg_cost_per_unit
FROM shipment AS s
JOIN transportation_cost AS tc
    ON tc.warehouse_id = s.warehouse_id
   AND tc.market_id = s.market_id;
-- Expected: total transportation cost = 5680; weighted average = 4.30 cost units/unit.

-- 06. Transportation cost contribution by warehouse
SELECT
    s.warehouse_id,
    SUM(s.units_shipped) AS units_shipped,
    SUM(s.units_shipped * tc.cost_per_unit) AS transportation_cost,
    ROUND(SUM(s.units_shipped * tc.cost_per_unit)
          / NULLIF(SUM(s.units_shipped), 0), 2) AS weighted_cost_per_unit,
    ROUND(100.0 * SUM(s.units_shipped * tc.cost_per_unit)
          / NULLIF(SUM(SUM(s.units_shipped * tc.cost_per_unit)) OVER (), 0), 2)
          AS share_of_total_cost_pct
FROM shipment AS s
JOIN transportation_cost AS tc
    ON tc.warehouse_id = s.warehouse_id
   AND tc.market_id = s.market_id
GROUP BY s.warehouse_id
ORDER BY transportation_cost DESC, s.warehouse_id;
-- Expected: W3=2430, W2=1650, W1=1600 cost units.

-- 07. Transportation cost by market
SELECT
    s.market_id,
    SUM(s.units_shipped) AS units_received,
    SUM(s.units_shipped * tc.cost_per_unit) AS transportation_cost,
    ROUND(SUM(s.units_shipped * tc.cost_per_unit)
          / NULLIF(SUM(s.units_shipped), 0), 2) AS weighted_cost_per_unit
FROM shipment AS s
JOIN transportation_cost AS tc
    ON tc.warehouse_id = s.warehouse_id
   AND tc.market_id = s.market_id
GROUP BY s.market_id
ORDER BY transportation_cost DESC, s.market_id;

-- 08. Active shipping routes and their costs
SELECT
    s.warehouse_id,
    s.market_id,
    s.units_shipped,
    tc.cost_per_unit,
    s.units_shipped * tc.cost_per_unit AS route_transportation_cost
FROM shipment AS s
JOIN transportation_cost AS tc
    ON tc.warehouse_id = s.warehouse_id
   AND tc.market_id = s.market_id
WHERE s.units_shipped > 0
ORDER BY route_transportation_cost DESC, s.warehouse_id, s.market_id;
-- Expected: 8 active routes out of 21 possible routes.

-- 09. Market sourcing: single versus multiple warehouses
SELECT
    m.market_id,
    m.demand,
    COUNT(s.warehouse_id) FILTER (WHERE s.units_shipped > 0)
        AS supplying_warehouses,
    CASE WHEN COUNT(s.warehouse_id) FILTER (WHERE s.units_shipped > 0) > 1
         THEN 'Multiple warehouses'
         ELSE 'Single warehouse'
    END AS sourcing_type
FROM market AS m
LEFT JOIN shipment AS s
    ON s.market_id = m.market_id
GROUP BY m.market_id, m.demand
ORDER BY m.market_id;
-- Expected: M4 has two supplying warehouses; the other markets have one.

-- 10. Validation: flag any warehouse capacity or market demand issues
WITH warehouse_checks AS (
    SELECT w.warehouse_id, w.capacity, COALESCE(SUM(s.units_shipped),0) AS shipped
    FROM warehouse w
    LEFT JOIN shipment s ON s.warehouse_id = w.warehouse_id
    GROUP BY w.warehouse_id, w.capacity
), market_checks AS (
    SELECT m.market_id, m.demand, COALESCE(SUM(s.units_shipped),0) AS received
    FROM market m
    LEFT JOIN shipment s ON s.market_id = m.market_id
    GROUP BY m.market_id, m.demand
)
SELECT 'Warehouse capacity exceeded' AS issue, warehouse_id AS entity_id
FROM warehouse_checks WHERE shipped > capacity
UNION ALL
SELECT 'Market demand not exactly fulfilled' AS issue, market_id AS entity_id
FROM market_checks WHERE received <> demand
UNION ALL
SELECT 'Negative shipment quantity' AS issue,
       warehouse_id || '-' || market_id AS entity_id
FROM shipment WHERE units_shipped < 0;
-- Expected: zero rows.
