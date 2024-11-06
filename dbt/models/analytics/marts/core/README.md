# Marts Core Schema
## Overview
The Marts Core Schema is the cornerstone of Deel’s data architecture. It models essential data objects that are critical to various products and analytics audiences across the organization. This schema serves as the single source of truth for metrics and data objects, ensuring consistency and reliability across teams.

## Purpose of the Core Schema
The Core Schema is designed to:
* **Centralize Data Objects:** Define and centralize fundamental data objects that are referenced across multiple models and teams.
* **Standardize Metrics:** Create tables that serve as the single source of truth for key business metrics.
* **Support Time-Based Analysis:** Provide structures that facilitate the tracking of object lifecycles and metrics over time.

## Schema Structure
### Foundational Dimension Tables
Purpose: To model core objects at Deel, such as contracts, organizations, and profiles. Each table represents a key entity with one row per unique instance of the object (e.g., one row per contract_id).

Examples:
* `dim_organization`
* `dim_legal_entity`
* `dim_team`
* `dim_profile`
* `dim_contracts`

### Core Metric Activity Tables
Purpose: To aggregate and track key metrics over time, usually at a daily or monthly granularity. These tables are crucial for monitoring performance and usage metrics.

Examples:
* `fact_organization_product_monthly`
* `fact_organization_monthly`
* `fact_region_product_monthly`

### Feature Usage Activity Tables
Purpose: To standardize product usage reporting at the organization level. These tables track metrics related to product usage, typically at a daily granularity, allowing for consistent reporting and analysis across different entities.

Examples:
* `fact_organization_product_features_usage_daily`

## Entity-Relationship Diagram (ERD)
The Entity-Relationship Diagram (ERD) for the Core Schema visually represents the relationships between the core objects and the various activity and metric tables. This diagram is essential for understanding how different data objects interact within the schema and how they relate to the broader data architecture at Deel.

🚧 This section is a work in progress...
