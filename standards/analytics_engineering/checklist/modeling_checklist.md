# Modeling Checklist

Modeling is a meticulous process that requires attention to detail and adherence to best practices. To ensure consistency and accuracy throughout the development cycle, we've crafted a comprehensive modeling checklist. Whether you're adding a new data source or creating various types of models, following this checklist will streamline your workflow and maintain the integrity of your database. 

Below we will highlight key steps for the following operations:
1. Adding a new dbt **source**
2. Adding a **base** model to combine or enhance similar sources
3. Adding a **staging** model to prepare and lightly transform a source/base file
4. Adding an **intermediate** model to enhance a model by introducing other data objects
5. Adding a **mart** model to present a finalized data object intended to provide business insights
6. **Iterating on an existing model** and adding documentation downstream
7. Running **local test suite** prior to PR creation
8. **Deprecating** a dbt model

Let's dive into each step to ensure a seamless modeling experience.

## Adding a new source
- [ ] Investigate the new data source in the `RAW` database for nuances and inconsistencies
  - This is helpful for documentation and data validation
- [ ] Check if the new source belongs to an existing schema:
  - If the schema exists, then add the new source to the existing `_[schema]_sources.yml` file
  - If it does not exist, then add a new file named `_[schema]_sources.yml` to add the reference
- [ ] Within the `.yml` file, add freshness testing and documentation as needed

## Adding a [base](../documents/project_and_model_structure.md#base) model
- [ ] Base models are named / stored by source schema
  - Base models should be developed in the `transformation/staging/base/[schema]` directory and named with the `base_[schema]__[entity]s.sql` convention
- [ ] Materialize as a `view`
- [ ] Models' group assignment and descriptions need to be documented in a dedicated `[model_name].yml` file
- [ ] Add testing for the Base model
  - **At a minimum, all models should test uniqueness.** We often see duplicate data from external systems, and even our product datasets

## Creating a [staging](../documents/project_and_model_structure.md#staging) model
- [ ] Staging models are named / stored by source schema
  - Staging model should be developed in the `transformation/staging/[schema]` directory and named with the `stg_[schema]__[entity]s.sql` convention.
- [ ] Follow standard formatting for Staging models
  - Materialize as a `view` (if performance becomes an issue, consider a different materialization)
  - Create a single `final` CTE to reference the source and a `select` statement referencing `final`
  - Filter out `_fivetran_deleted` and `deleted_at`
  - Unpack semi-structured data to dedicated columns, and avoid passing semi-structured columns downstream
- [ ] Add documentation for the Staging model and each column ingested from the source
  - Models' group assignment and descriptions need to be documented in a dedicated `[model_name].yml` file. We store all `.yml` files in a single `_model_descriptions` subdirectory.
  - We create a single `[model_name].md` file per .sql model to store descriptions for source tables. We store all docs files for a schema in a `_field_descriptions` subdirectory
    - Utilize the [Quick Documentation](../documents/documentation_and_tests.md#field-descriptions) in PyCharm to carry over PostgreSQL descriptions
- [ ] Add testing for the Staging model
  - **At a minimum, all models should test a primary key is unique and not_null.** We often see duplicate data from external systems, and even our product datasets

## Creating an [intermediate](../documents/project_and_model_structure.md#intermediate) model
- [ ] Intermediate models are stored by domain, and named by the entity they measure
  - These models are organized in the `transformation/intermediate/[domain]` directory 
  - Intermediate models should be named by entity and verb if applicable, `int_[entity]s_[verb]s.sql`
- [ ] Follow standard formatting for Intermediate models
  - Avoid passing semi-structured data objects from the source to downstream models
  - Reduce the number of `ref`s in your code, utilize `importing CTEs` to reference a model once and reference the CTE in continued usage
- [ ] Document new fields in a `[model_name].md` file, store these files under the `intermediate/[domain]/_field_descriptions` directory
  - These field descriptions can then be referenced in downstream model `.ymls` that utilize them
- [ ] Add group assignment and model descriptions to unique `[model_name].yml` files and store them in the corresponding `_model_descriptions` subdirectory
- [ ] Add data validation as required
  - We utilize the Intermediate layer to perform JOINs and complex aggregations, so it's a best practice to at least test a primary key is unique and not_null.
  - In addition, we do transformation in the Intermediate layer that we want to re-use in other places. 

## Creating a [mart](../documents/project_and_model_structure.md#marts) model
- [ ] Mart models are stored by domain, and named by the entity they measure
  - These models are organized in the `analytics/marts/[domain]` directory 
- [ ] Follow standard formatting for Mart models
  - Avoid passing semi-structured data objects from the source to downstream models
  - Reduce the number of `ref`s in your code, utilize `importing CTEs` to reference a model once and reference the CTE in continued usage
- [ ] If you create a field in `ANALYTICS`, document new fields in a `[model_name].md` file in the `marts/[domain]/_field_descriptions` subdirectory 
- [ ] Add group assignment and model descriptions to a unique `[model_name].yml` in the `/_model_descriptions` subdirectory for the schema/directory
- [ ] Add data validation as required
  - We utilize the Mart layer to perform JOINs, so it's a best practice to at least test a primary key is unique and not_null.

## Iterating on an existing model
- [ ] Isolate the given model that needs to be updated, and add the change to remove/add a new column or change logic
- [ ] After executing the change, run the model locally to review changes and downstream impacts
  - You can run the `dbt build -s [model_name]+1` command to ensure all child nodes (models and tests) build successfully
- [ ] In the case that you are adding, removing, or modifying a column, we should add or reflect the changes in the field description
  - Find the given model or an upstream model's `.md` file to add/apply the changes to existing field descriptions
  - If you are adding or modifying the name of a **docs block**, then be sure to update the model and downstream `.yml` files with the new naming convention
  - More details about **docs blocks and `.yml` implementation** can be found under [Field Descriptions](../documents/documentation_and_tests.md#field-descriptions)
- [ ] Before pushing to the remote branch, ensure that you have completed all local testing, see next step for more details.

## Running the local test suite
- [ ] After you have finalized your dbt changes, it is time to run our custom validation checks
  - On your local machine, execute `run_local_tests --parse` from any directory to run the local test suite
  - Review the CLI for validation results and warnings about changes to make
  - For more details on installation and the different checks we include, [see here](../orchestration/local_test_suite/README.md)
- [ ] After all fixes are applied and local tests pass, then push to remote branch and open a PR.

## Deprecating a dbt model
- [ ] Move the deprecated model to the `_deprecated` subdirectory within the parent directory (`transformation`, `analytics`, `outbound_integrations`, etc.)
- [ ] Add the `enabled = false` argument to the model's config block
- [ ] Disabling the model will result in deletion
  - Ensure there are no downstream dependencies (Looker and dbt) and alert stakeholder to the change
  - If Looker dependencies exist, update the Content Validator to remove deprecated content
- [ ] Document the reason for deprecation and any alternative models or data sources that replace the deprecated model
