# Intermediate Core Schema
## Overview
The Intermediate Core Schema is a crucial layer within Deel’s data architecture, designed to bring together core objects and enhance data products. This schema builds on the foundational models to provide enriched data structures that support advanced analytics and reporting across the organization.

## Purpose of the Core Schema
The Core Schema is designed to:
* **Enhance Data Products:** Combine core objects to form enriched data products that support more complex analytics. 
* **Facilitate Time-Based Analysis:** Provide structures that track object lifecycles and metrics over time, enabling detailed performance tracking. 
* **Support Cross-Model Integration:** Enable integration across multiple models and teams by creating standardized intermediate tables.

## Schema Structure
### 1. Foundational Intermediate Dimension Tables
**Purpose:** These are dimension tables for our core objects at Deel. Core objects are the building blocks for all other modeling. These include Invoices, Contracts, Organizations, and Profiles. These tables are dimensional, meaning that one row equals one unique record of that object. For example, one row in the invoice table equals one unique `invoice_id`. Against this unique ID, we attach vetted dimensions, logical classifiers, metric roll-ups, and related foreign keys.

These tables are often owned by a group of Analytics Engineers across many teams. For instance, `int_contracts` is owned by the Contracts AE working group, which consists of five AEs from four different teams. This collaborative ownership ensures that our foundational tables are robust, well-vetted, and meticulously maintained.

**Examples:**
* `int_contracts`
* `int_teams`
* `int_organization`
* `int_profile`

### 2. Foundational Intermediate Activity Tables
**Purpose:** These tables model the lifecycle of a product or service over time by recording one row per day for each active instance of an object. The most important example at Deel is `int_contract_activity_daily`, which prints one record per day for each active `contract_id`. These tables operate at the granularity of date and ID, capturing the "active" lifecycle of a product/service at Deel and monitoring slowly changing dimensions over time.

These models typically include supporting documentation with canonical activity definitions, such as the "All Contracts - Activity Rules." The tables are essential for tracking the activity status of records over time and analyzing how they evolve.

**Examples:**
* `int_contracts_payable_monthly`
* `int_contract_activity_daily`

### 3. Intermediate Core Metric Activity Tables
**Purpose:** These are fact tables at the granularity of date and ID. They serve as the building blocks for modeling aggregations over time. For example, the `int_organization_gmv_daily` table models GMV (Gross Merchandise Value) facts against a date and `organization_id`. For each organization, the model aggregates daily GMV for every day that the organization has existed, including all GMV at Deel.

These tables are crucial for modeling metrics over time, tracking feature usage, and enabling end-users to plot trends, dips, and increases more easily.

**Examples:**
* `int_organization_gmv_daily`
* `int_organization_revenue_daily`
* `int_organization_contracts_monthly`

### 4. Intermediate Feature Usage Activity Tables
**Purpose:** These tables create a single source of truth for all product usage at the organization level. The goal is to standardize product usage reporting across several grains (entity, contract, profile, etc.) that all roll up to the organization. These tables are designed in a long format, meaning each row represents one metric for one day for one organization.

**Examples:**
* `int_organization_product_features_usage_daily`
* `int_organization_product_features_usage_monthly`
* `int_contract_features_daily` 
* `int_profile_features_daily` 
* `int_entity_features_daily` 
* `int_organization_features_daily`

## Entity-Relationship Diagram (ERD)
The Entity-Relationship Diagram (ERD) for the Core Schema visually represents the relationships between the core objects and the various activity and metric tables. This diagram is essential for understanding how different data objects interact within the schema and how they relate to the broader data architecture at Deel.

🚧 This section is a work in progress...
