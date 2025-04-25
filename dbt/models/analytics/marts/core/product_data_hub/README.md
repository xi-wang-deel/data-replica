# Product Data Hub (PDH)

## What is PDH?
The Product Data Hub is a set of dbt models that have been developed as part of an initiative to centralize product features and standardize their usage monitoring. 
The goal is to have a unique way of tracking product usage so we can rely on a single source of truth that is shared across teams.

Any feature for which we want to track its usage (either at an organization level, or at a more macro level) needs to be implemented in PDH models.
All features implemented in PDH models need to follow the same implementation (details below).


## Responsibilities
* Data Analyst: gathers feature definitions and additional information with product team, share them in [Features List - Product Data Hub](https://docs.google.com/spreadsheets/d/177LiqbfdC5lH8pqvmA9hsj03Y5OscInTHJSq0WQ91dQ/edit?gid=16448764#gid=16448764)
* Maciej Szturo & Isin Pesch: centralize existing features, validate new features definition, consulting role for project ideas based on PDH models
* Data platform team: define models architecture, ensure models correct performance and scalability, share AEs how models should be used and maintained
* Analytics Engineer: implements new features, edits existing ones if necessary


## Contribute to PDH (how to add a new feature)
See this document for a step-by-step guide on how to add a new feature to PDH models: [Contribute to PDH](https://github.com/letsdeel/data/blob/master/dbt/models/transformation/intermediate/core/product_data_hub/README.md)
