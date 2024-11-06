# Analytics Engineering Guidelines

## Intro
Welcome to the documentation for the Analytics Engineering function at Deel, where we leverage the power of dbt (data build tool) to unlock insights and drive data-informed decisions. This comprehensive guide is designed to offer a holistic understanding of our analytics engineering processes, from the foundational background context to the details of modeling, testing, and documenting dbt models. 

This document will provide a hub for different areas and tools that we utilize within our development workflow. Please see below for details about each section and a link to navigate for more context. 

## Modeling Checklist
We have created a [modeling checklist](checklist/modeling_checklist.md) for details about different scenarios.

## [dbt Guidelines](documents/dbt_guide.md)
Explore the fundamental concepts that shape our usage of dbt. Understand conventions and key functionality that we rely on to continue building our analytics platform.
* `dbt Docs` and Lineage (how to use the UI)
* Model Configuration and different parameters
* How to use the dbt Command Line and Flags

## [Project & Model Structure](documents/project_and_model_structure.md)
Navigate through the structure of our dbt projects. Learn how we organize and manage our analytics codebase, ensuring clarity, collaboration, and maintainability in our data modeling efforts.

See the above link for information about:
* Project structure
  * Lineage
  * Directory/schema structure
  * Deprecating models
* Details/recommendations about model types 
  * Staging, Intermediate, Marts, etc.
* Snapshots
* Seeds
* Macros

## [Formatting and Validation](documents/formatting_and_validation.md)
Gain insights into the general principles and formatting standards adhered to in our dbt projects.
* SQL Lint
* SQL Formatting
* Modeling best practices
* Details/link to dbt Validation Checks

## [Tags & Materializations](documents/tags_and_materialization.md)
Discover how we utilize tags and materializations to enhance the functionality and performance of our dbt models. Learn about the strategic use of these features to optimize data processing and retrieval.
* What Tags are available, and what purpose do they serve?
* Different types of Materializations
  * Incremental Strategies and Tips

## [Documentation & Tests](documents/documentation_and_tests.md)
Learn about the crucial aspects of documenting and testing dbt models. Understand the practices that ensure clarity, traceability, and reliability in our analytics outputs. 
* Documenting models in a dedicated '.yml' file
* Documenting individual fields, utilizing `doc blocks`
* Setting up testing on each model/field
  * How do we get alerted to test failures/warnings?
