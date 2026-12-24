# Supply-Chain-Optimization-Analytics

## Project Overview

An end-to-end supply chain analytics project integrating Python, PostgreSQL, and Power BI to optimize transportation costs, evaluate warehouse utilization, and analyze distribution performance.

## Business Problem

How can a distribution network fulfill market demand while minimizing transportation costs and respecting warehouse capacity constraints?

The project models a supply chain network consisting of:

- 3 warehouses
- 7 markets
- 21 potential transportation routes
- 2,100 units of available warehouse capacity
- 1,320 units of market demand

## Tools and Technologies

- Python
- Pandas
- NumPy
- SciPy (Linear Programming)
- PostgreSQL
- pgAdmin 4
- Microsoft Power BI
- Jupyter Notebook

## Project Methodology

### 1. Data Preparation

Created structured datasets representing warehouse capacities, market demand, transportation costs, and shipment quantities.

### 2. Transportation Optimization

Developed a linear programming model using SciPy's linprog solver to minimize total transportation costs while satisfying market demand and warehouse capacity constraints.

### 3. SQL Analytics

Designed a relational PostgreSQL database with primary and foreign key relationships.

Developed analytical queries to evaluate warehouse utilization, demand fulfillment, shipment allocation, transportation costs, and distribution performance.

### 4. Power BI Dashboard

Developed an interactive dashboard featuring:

- Total units shipped
- Total transportation cost
- Average transportation cost per unit
- Warehouse-level shipment analysis
- Market-level shipment analysis
- Transportation cost breakdowns
- Interactive warehouse and market filters

## Power BI Dashboard

The interactive Power BI dashboard visualizes shipment distribution, transportation costs, and warehouse-level performance across the supply chain network.

![Supply Chain Analytics Dashboard](images/SC%20optimization%20dashboard%20project%202.png)

## Key Results

| Performance Metric | Result |
|---|---:|
| Total Warehouse Capacity | 2,100 units |
| Total Market Demand | 1,320 units |
| Total Units Shipped | 1,320 units |
| Minimum Transportation Cost | 5,680 |
| Average Cost Per Unit | 4.30 |
| Demand Fulfillment | 100% |
| Overall Capacity Utilization | 62.86% |
| Unused Warehouse Capacity | 780 units |
| Active Transportation Routes | 8 out of 21 |

## Warehouse Utilization

| Warehouse | Capacity | Units Shipped | Utilization |
|---|---:|---:|---:|
| W1 | 700 | 350 | 50.00% |
| W2 | 800 | 370 | 46.25% |
| W3 | 600 | 600 | 100.00% |

## Key Business Insights

- The optimized distribution plan fulfills demand across all seven markets.
- Warehouse W3 operates at full capacity, indicating a potential capacity bottleneck.
- Warehouses W1 and W2 retain a combined 780 units of unused capacity.
- The optimized shipment plan uses only 8 of the 21 available transportation routes.
- Linear programming supports cost-efficient resource allocation and distribution planning.

## Repository Structure

    data/       - Project datasets
    python/     - Python optimization notebook
    sql/        - Database schema and analytical queries
    powerbi/    - Interactive Power BI dashboard
    images/     - Dashboard screenshots

## Project Assumptions and Limitations

- The project uses a modeled supply chain scenario.
- Transportation costs are assumed to be linear.
- Warehouse capacity and market demand are fixed for the planning period.
- Transportation costs are expressed in model cost units.
- The results represent an optimized scenario rather than realized commercial cost savings.

## Author

Nishant Chavan

