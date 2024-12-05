# Product Data Hub (PDH)

## What is PDH?
The Product Data Hub is a set of dbt models that have been developed as part of an initiative to centralize product features and standardize their usage monitoring. The goal is to have a unique way of tracking product usage so we can rely on a single source of truth that is shared across teams.

Any feature for which we want to track its usage (either at an organization level, or at a more macro level) needs to be implemented in PDH models.
All features implemented in PDH models need to follow the same implementation (details below).


## Responsibilities
* Data Analyst: gathers feature definitions and additional information with product team, share them in Features List - Product Data Hub
* Maciej Szturo: centralizes existing features, validates new features definition, consulting role for project ideas based on PDH models
* Data platform team: define models architecture, ensure models correct performance and scalability, share AEs how models should be used and maintained
* Analytics Engineer: implements new features, edits existing ones if necessary

## PDH models architecture
![pdh_models_architecture](https://github.com/user-attachments/assets/d0b9c6b0-8648-4087-b5be-07440cf813b0)


## Models List
| Model                                             | Grain                          | Description                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
|:--------------------------------------------------|:-------------------------------|:------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `dim_product_features`                            | feature                        | Contains all features that are currently tracked, with additional information. <br/> Is the single source of truth for every feature-related information (name, description, category, adoption threshold…)                                                                                                                                                                                                                                                                                                                               |
| `int_xxx_features_daily`                          | object X day X feature         | Contain the implementation of the features (and their metric). <br/> They are separated into 5 different models, representing the 5 objects from which features can be built (entities, contracts, hris profiles, organizations, profiles). <br/> For each of the models, a date spine is defined used every time a feature is added (in a new CTE), see [Contribute to PDH (how to add a new feature)](https://docs.google.com/document/d/1XmLVgetVckGBgXSKgdFHBQCQyVFa4RS-Bi8m_kk5_FE/edit?tab=t.0#heading=h.q8mj4shb49e5) more details |
| `int_organization_product_features_usage_daily`   | organization X day X feature   | Aggregates features defined in `int_xxx_features_daily` models and generates a date spine for every organization and every feature to show the metric value of the given feature. <br/> This is the most granular PDH model. <br/> Important: features should only be surfaced here, the definition should be one in `int_xxx_features_daily`, not here.                                                                                                                                                                                  |
| `int_organization_product_features_usage_monthly` | organization X month X feature | Monthly version of `int_organization_product_features_usage_daily`. <br/> Should be preferred vs `int_organization_product_features_usage_daily` for performance purposes every time the daily grain is not needed. <br/> Monthly model is surfaced into Looker under the same name.                                                                                                                                                                                                                                                      |
| `dim_organization_product_adoption`               | organization X feature         | Aggregates features information to show first adoptions and time to value. <br/> This model should be preferred anytime the date component is not needed                                                                                                                                                                                                                                                                                                                                                                                  |


## Contribute to PDH (how to add a new feature)
See this document for a step-by-step guide on how to add a new feature to PDH models: [Contribute to PDH](https://docs.google.com/document/d/1XmLVgetVckGBgXSKgdFHBQCQyVFa4RS-Bi8m_kk5_FE/edit?tab=t.0#heading=h.q8mj4shb49e5)
