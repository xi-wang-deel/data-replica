# dbt CI Tests
## Intro
This directory serves as a centralized repository for all documentation and details related to our dbt CI Tests. It provides a comprehensive overview of the tests that ensure the integrity, accuracy, and consistency of our data models within the dbt project.

## Purpose
The primary purpose of these dbt CI Tests is to validate the quality and reliability of our contributions to the dbt project. By rigorously testing our data models, configurations, and directory structures, we aim to maintain high standards and ensure that our development process runs smoothly and efficiently.

## Test Details

<details>
<summary> <code>test dbt docs</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_docs_test.py"> dbt_docs_test.py </a></a> </summary><p></p>

The dbt docs test runs through the files changed to validate that the proper documentation is prepared per directory.

Specifically, we are validating the following conditions:
1. ALL staging models have a corresponding `.yml` and `.md` file in their respective directories. 
2. All `intermediate` and `marts` files have a corresponding `.yml` file.
3. All `.yml` files must contain a single model definition.
4. All `.yml` model definitions (names) need to match the file name
</details>

<details>
<summary> <code>test dbt directories</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_dir_test.py"> dbt_dir_test.py </a></a> </summary><p></p>

The dbt directory test is used to confirm that the files modified in a branch are developed within permitted directories. We store our permitted directories on the [schema_structure.csv](schema_structure.csv).

During this validation check, we check to see if the parent directories in the CSV are being modified. If yes, then the changes have to include permitted child directories. 

You can modify the list of permitted directories by updating the CSV file and submitting the PR for review by the @data-platform team.

</details>

<details>
<summary> <code>test mandatory model tests</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_mandatory_tests_check.py"> dbt_mandatory_tests_check.py </a></a> </summary><p></p>

The mandatory tests check is utilized to validate that each layer has the proper testing implemented in our `model.yml` files.

Specifically, this test will validate the following:
1. ALL staging models have a `.yml` file defining at least one `unique` and `not_null` test
2. ALL models with a `join` clause contain at least one `unique` and `not_null` test.
3. ALL tests are required to use the `data_tests` syntax
4. ALL models are required to use the `models` syntax

</details>

<details>
<summary> <code>test schema</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_schema_test.py"> dbt_schema_test.py </a></a> </summary><p></p>

The dbt schema test is very similar to the directory test. We use this to confirm that the files modified are developed within permitted directory/schema combination. We store our permitted combinations on the [schema_structure.csv](schema_structure.csv).

During this validation check, we check to see if modified model is being materialized in a schema that is permitted within the directory the model is located within. 

An example of this would be a `transformation/contracts` model being materialized under the `payroll` schema. This would error and alert the developer that `payroll` is not a permitted schema in the `contracts` directory.

</details>

<details>
<summary> <code>test dbt configs</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_configs_check.py"> dbt_configs_check.py </a></a> </summary><p></p>

The configs check is a test to confirm that dbt models are properly configured within the project. This includes multiple attributes, see below for details. 

1. All files have an assigned `dbt group`
2. All incremental models have a `transient = false` configuration set

Note, the `dbt group` is configured in the [groups.yml](../../dbt/models/groups.yml) file and attributed per `model.yml`.
</details>

<details>
<summary> <code>test model reference</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_model_reference_test.py"> dbt_model_reference_test.py </a></a> </summary><p></p>

The dbt reference check is utilized to ensure that our DBs and directories are maintaining a proper lineage in terms of modeling pipelines. For example, we don't want to source files directly in `analytics`, as we first need to stage the source. 

Specifically, we validate the following referential constraints:
1. `transformation` can reference `transformation`, `raw`, and shared DBs
2. `analytics` can reference `analytics` and `transformation`
3. `outbound_integrations` can reference `outbound_integrations`, `reporting`, `analytics`, and `transformation`
4. `data_science` can reference `data_science`, `reporting`, `analytics`, and `transformation`
5. `reporting` can reference `reporting`, `analytics`, and `transformation`
6. `people_analytics` can reference `people_analytics`, `analytics`, and `transformation`
</details>

<details>
<summary> <code>test dbt deprecation</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_deprecation_test.py"> dbt_deprecation_test.py </a></a> </summary><p></p>

The dbt deprecation test runs through the files changed to validate against our [dbt Model Deprecation](../../standards/analytics_engineering/documents/project_and_model_structure.md#dbt-model-deprecation) standards.

This check is validating the following conditions:
1. ALL file paths containing `/_deprecated` are located in one of the following directories:
   1. `dbt/models/analytics/_deprecated/`
   2. `dbt/models/transformation/_deprecated/`
   3. `dbt/models/reporting/_deprecated/`
   4. `dbt/models/outbound_integrations/_deprecated/`
   5. `dbt/models/people_analytics/_deprecated/`
2. All models within the `/_deprecated` directories need to have the `enabled = False` configuration set

**This check is crucial for our project integrity as we skip the `/_deprecated` directories when running our different dbt checks.**
</details>

<details>
<summary> <code>validate impact analysis configs</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_ci_impact_analysis_config_test.py"> dbt_ci_impact_analysis_config_test.py </a></a> </summary><p></p>

Prior to executing the `dbt_ci_impact_analysis` script, we first need to validate the configurations entered into the `meta` argument for each model. This check is also included locally, but requires the `--parse` command.

During the validation script, we are checking the following for modified files that contain the meta `impact_analysis_arguments` argument:
1. Ensures that `impact_analysis_arguments` contains the required keys: `dimension`, `date_field`, and `metrics`. 
2. Validates that the `dimension` and `date_field` values exist in the model's columns. 
3. Validates the structure and operations in the `metrics` field. 
4. Ensures that all `aggregation_types` are valid and that metric columns exist in the model's columns.

* `required_keys` = {`dimension`, `date_field`, `metrics`}
* `valid_metrics_operations` = {`sum`, `count_distinct`, `count`, `average`, `min`, `max`, `mean`, `median`}

If any configuration is incorrect, we will fail the test and omit a message with the error. This is why local testing is so IMPORTANT.
</details>

<details>
<summary> <code>run impact analysis</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_ci_impact_analysis.py"> dbt_ci_impact_analysis.py </a></a> </summary><p></p>

The CI Impact Analysis check is not a validation of dbt standard, instead comparing SQL output between databases to warn about possible unintended changes. This test requires that a model have a `meta` property with a configured `impact_analysis_arguments` argument. We ONLY run impact analysis for specified arguments. 

See [here](../../standards/analytics_engineering/documents/documentation_and_tests.md) for more info about how to configure models for testing.

See below for detailed procedure:
1. Parse models `impact_analysis_arguments` present and assign values to variables
2. Execute a SQL query to validate information schema and column existence between production and PR DB
   1. If the testing argument specifies columns and aggregation, we query to confirm those columns exist in both DBs 
   2. If the argument is all_numeric_columns, we run validation for all columns with type number or float
3. Post column validation, execute aggregate metric comparison
   1. Build the aggregate query
      1. Aggregate by dimension provided
      2. Aggregate each metric by aggregation type provided
      3. Filter by date_field provided for last 6 completed months
   2. Build query for PR and production DB, then join and compare each metric value
   3. Filter for metrics with _diff_ above 0
4. Send a message to the PR with summary stats for metric differences
5. Log details in CI, including value difference by dimension, per column showing a difference

Notes:
* We do not execute a full refresh in the CI, any testing on incremental table will only reflect changes on rows inserted/updated
* We can see differences due to latency between build times, example being models on the `dbt_core_midnight` DAG can have changes when built midday
* This test cannot be executed locally at the moment
</details>

<br>

<details>
<summary>The following checks are in <code>development</code></summary><p></p>

<details>
<summary> <code>test dbt file</code> | <a href ="https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_syntax_check.py"> dbt_syntax_check.py </a></a> </summary><p></p>

This check is for validation SQL file syntax to ensure it meets certain standards and contains all needed arguments. 

Below are the items we currently check for:
1. Check if `schema` is present in the model config block
2. Check if `materialized` is present in the model config block
3. All incremental models have a `transient = false` configuration set
4. Check for double quotes in config/ref blocks 
5. Checks for hardcoded SQL references
6. Validate `database` declaration based on directory 
   1. the `analytics` directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable 
   2. the `reporting` directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable 
   3. the `data_science` directory requires the `SNOWFLAKE_DATA_SCIENCE_DB` env variable 
   4. the `outbound_integrations` directory requires the `SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB` env variable 
   5. the `people_analytics` directory new the `SNOWFLAKE_PEOPLE_ANALYTICS_DB` env variable 
   5. the `customer_analytics` directory new the `SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB` env variable 
   6. the `transformation` directory new the `None`

`</details>

</details>

## dbt Test Feedback
During the development process, you may find issues or possible improvements for the existing dbt CI Tests. If you have any feedback/suggestions to log, please do so on this [CI Check Feedback](https://docs.google.com/spreadsheets/d/1Vbs3v9BUFEOzLjAaxjRBnY_1ni_MLCWbE4cIWTm_0CA/edit?gid=0#gid=0) spreadsheet.
1. Use the dropdown in the `ci_test_name` column to select a given test
2. Add your name to the `owner` column
3. Add a `description` of the issue/improvement
4. Add a `link_to_example` displaying the issue/improvement

The remaining columns are for the Data Platform team to update. Once added, you can ping the @data-platform team about the feedback!

## Conclusion
This directory serves as a comprehensive guide to the dbt CI Tests and validation. As a reminder, please do not hesitate to reach out to @data-platform if you have any questions, and your feedback is appreciated!
