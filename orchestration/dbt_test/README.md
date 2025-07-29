# dbt Checks
## Intro
This directory serves as a central repository for all documentation related to the dbt checks we run within the project. It offers a detailed overview of each test, outlining what it validates to ensure the integrity, accuracy, and consistency of our data models.

The main objective of these dbt checks is to uphold a clean and efficient project by verifying the quality and reliability of our data models, configurations, and directory structures. Through thorough validation, we aim to maintain high standards and support a smooth, efficient development process.

## dbt Checks Details

### Primary Checks
Primary dbt Checks are scripts that we execute as a part of the `run_dbt_checks` package.

<details>
<summary> dbt_deprecation_test.py </summary><p></p>

The dbt deprecation test runs through the files changed to validate against our [dbt Model Deprecation](../../standards/analytics_engineering/documents/project_and_model_structure.md) standards.

This check is validating the following conditions:
1. ALL file paths containing `/_deprecated` are located in one of the following directories:
   1. `dbt/models/analytics/_deprecated/`
   2. `dbt/models/transformation/_deprecated/`
   3. `dbt/models/reporting/_deprecated/`
   4. `dbt/models/outbound_integrations/_deprecated/`
   5. `dbt/models/people_analytics/_deprecated/`
2. All models within the `/_deprecated` directories need to have the `enabled = False` configuration set.

**This check is crucial for our project integrity as we skip the `/_deprecated` directories when running our different dbt checks.**

See code [here.](dbt_deprecation_test.py)

</details>


<details>
<summary> dbt_docs_test.py </summary><p></p>

The dbt docs test runs through the files changed to validate that the proper documentation is prepared per directory.

Specifically, we are validating the following conditions:
1. ALL staging models have a corresponding `.yml` and `.md` file in their respective directories. 
2. All `intermediate` and `marts` files have a corresponding `.yml` file.
3. Documentation files need to align with `.sql` file names.
4. All `.md` files are located in the `_field_descriptions` directory.
5. All `.yml` files are located in the `_model_descriptions` directory.

See code [here.](dbt_docs_test.py)

</details>


<details>
<summary> dbt_structure_check.py </summary><p></p>

The dbt schema and directory test ensures that modified files are developed within allowed directory and schema combinations, as defined in the [schema_structure.csv](schema_structure.csv). This unified test validates that models are materialized in permitted schemas based on the directory they reside in, while also confirming that changes are made within approved directories.

During this check, we verify two things:
1. The modified model's schema aligns with the directory it is located in. For example, a model in the `transformation/contracts` directory should not be materialized under the `payroll` schema. Such a mismatch would trigger an error and notify the developer that `payroll` is not permitted for models in the `contracts` directory.
2. Any changes made to parent directories listed in the CSV must also adhere to the permitted child directories. 

If needed, the list of permitted directory and schema combinations can be modified by updating the CSV and submitting a PR for review by the @data-platform-oncall-engineers.

See code [here.](dbt_structure_check.py)

</details>


<details>
<summary> dbt_yml_check.py </summary><p></p>

This check is for validation `.yml` file syntax to ensure it meets certain standards and contains all needed arguments. 

Specifically, this test will validate the following within a `.yml`:
1. Check that the `models` key is defined and there is a single model defined per file
2. Check that the model `name` defined matches with the `.yml` file name 
3. Check if the `group` key is present the `.yml` file
4. Check that staging models have a `.yml` file defining at least one `unique` and `not_null` test
5. Check that models with a `join` clause contain at least one `unique` and `not_null` test. 
6. Check that tests are using the `data_tests` syntax

See code [here.](dbt_yml_check.py)

</details>


<details>
<summary> dbt_syntax_check.py </summary><p></p>

This check is for validation SQL file syntax to ensure it meets certain standards and contains all needed arguments. 

Below are the items we currently check for:
1. Check if `schema` is present in the model config block
2. Check if `materialized` is present in the model config block
3. All incremental models have a `transient = false` configuration set
4. Check that models ONLY use single quotes in config/ref blocks 
5. Checks that there are NO hardcoded SQL references
6. Validate `database` declaration based on directory 
   1. The `analytics` directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable 
   2. The `reporting` directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable 
   3. The `data_science` directory requires the `SNOWFLAKE_DATA_SCIENCE_DB` env variable 
   4. The `outbound_integrations` directory requires the `SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB` env variable 
   5. The `people_analytics` directory new the `SNOWFLAKE_PEOPLE_ANALYTICS_DB` env variable 
   5. The `customer_analytics` directory new the `SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB` env variable 
   6. The `transformation` directory new the `None`

See code [here.](dbt_syntax_check.py)

</details>


<details>
<summary> dbt_model_reference_test.py </summary><p></p>

The dbt reference check is utilized to ensure that our DBs and directories are maintaining a proper lineage in terms of modeling pipelines. For example, we don't want to source files directly in `analytics`, as we first need to stage the source. 

Specifically, we validate the following referential constraints:
1. `transformation` can reference `transformation`, `raw`, and shared DBs
2. `analytics` can reference `analytics` and `transformation`
3. `outbound_integrations` can reference `outbound_integrations`, `reporting`, `analytics`, and `transformation`
4. `data_science` can reference `data_science`, `reporting`, `analytics`, and `transformation`
5. `reporting` can reference `reporting`, `analytics`, and `transformation`
6. `people_analytics` can reference `people_analytics`, `analytics`, and `transformation`

See code [here.](dbt_model_reference_test.py)

</details>

<details>
<summary> dbt_materialization_check.py </summary><p></p>

The dbt materialization check is utilized to ensure that the correct materialization is being used for each model.
* Light sql transformations should be materialized as views.
* Heavier transformations should be materialized as table (or incremental model).
A transformation is considered heavy if it has a join, a window function, an array flattening, or any kind of aggregation (group by, distinct...)

See code [here.](dbt_materialization_check.py)

</details>

<details>
<summary> dbt_project_models_owner_meta_tags.py </summary><p></p>

The `dbt_project_models_owner_meta_tags.py` script ensures that all changed dbt models have an `owner` meta tag defined in the `dbt_project.yml` file. <br> 
Here is an example of owner meta tag implemented in the `business_control` mart:
```yaml
marts:
  business_control:
    +meta:
      owner: fintech_analytics
```
This check is critical for attributing proper dbt model ownership used to assign models costs in select.dev


**Example Output** <br>
If models are missing the `owner` meta tag, the script will output:
```shell
The following models do not have an owner meta tag added in the dbt_project.yml config file:
- `<model_path_1>`
- `<model_path_2>`

⚠ Make sure to build the models before running the `run_dbt_check` command.
```
See code [here.](dbt_project_models_owner_meta_tags.py)

</details>



### Secondary Checks
Secondary dbt Checks are scripts that we run outside the `run_dbt_checks` package. These are added to systems like the PR workflow and the local test suite to enhance developers capabilities.

<details>
<summary> dbt_ci_impact_analysis_config_test.py </summary><p></p>

Prior to executing the `dbt_ci_impact_analysis` script, we first need to validate the configurations entered into the `meta` argument for each model. This check is also included locally, but requires the `--parse` command.

During the validation script, we are checking the following for modified files that contain the meta `impact_analysis_arguments` argument:
1. Ensures that `impact_analysis_arguments` contains the required keys: `dimension`, `date_field`, and `metrics`. 
2. Validates that the `dimension` and `date_field` values exist in the model's columns. 
3. Validates the structure and operations in the `metrics` field. 
4. Ensures that all `aggregation_types` are valid and that metric columns exist in the model's columns.
4. Ensures that all `thresholds` values are able to convert to a numeric type.

* `required_keys` = {`dimension`, `date_field`, `metrics`}
* `valid_metrics_operations` = {`sum`, `count_distinct`, `count`, `min`, `max`, `avg`, `median`}

If any configuration is incorrect, we will fail the test and omit a message with the error. This is why local testing is so IMPORTANT.

See code [here.](dbt_ci_impact_analysis_config_test.py)

</details>


<details>
<summary> dbt_ci_impact_analysis.py </summary><p></p>

The CI Impact Analysis check is not a validation of dbt standard, instead comparing SQL output between databases to warn about possible unintended changes. This test requires that a model have a `meta` property with a configured `impact_analysis_arguments` argument. We ONLY run impact analysis for specified arguments. 

See [here](../../standards/analytics_engineering/documents/documentation_and_tests.md) for more info about how to configure models for testing.

See below for detailed procedure:
1. Parse models `impact_analysis_arguments` present and assign values to variables
   1. We will leverage the `depends_on` object to isolate parent/child nodes
   2. If a parent node is altered, we will support execution of impact analysis on the child node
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
* When testing against an incremental model, you may need to apply a full refresh label to trigger the full build
* We can see differences due to latency between build times, example being models on the `dbt_core_midnight` DAG can have changes when built midday
* This test can be executed locally using the`-i` flag on the `run_local_tests` command

See code [here.](dbt_ci_impact_analysis.py)

</details>


<details>
<summary> dbt_model_runtime_check.py </summary><p></p>

This check is for sending a message post `dbt build`. We review the run results for the dbt execution to trigger a message containing models that ran for over 3 minutes.

In addition to outputting the runtime summary, we provide a link to the Snowflake Query Profile for a more indepth analysis of query performance.

See code [here.](dbt_model_runtime_check.py)

</details>


<details>
<summary> dbt_tag_sequencing_check.py </summary><p></p>

This script helps identify potential scheduling conflicts in our data models. It ensures that when changes are made, parent models (which other models depend on) are not scheduled to refresh at a slower frequency slowly than their child models. For example, it flags situations where a parent model runs daily, but a child model runs hourly.

The script checks for these conflicts by reviewing changed models, comparing their refresh schedules, and notifying developers if adjustments are needed.

Here's the list of DAGs included in the validation:
* dbt_core_deel_databases
* dbt_jira
* dbt_core_customer_support_playvox
* dbt_gainsight
* dbt_core_customer_support
* dbt_core_midnight
* dbt_bi_daily
* dbt_attribution_model
* dbt_legalpad_models
* dbt_deel_databases_quick_sync

See code [here.](dbt_tag_sequencing_check.py)

</details>

<details>
<summary> files_types_combined_changes_check.py </summary><p></p>

The check is for alerting developers of file changes that combine different files types. Two scenarios are checked: 
- Looker and non-Looker files changes: looks for changes that combine both Looker and Non-Looker file types. This alert is to ensure that developers take proper steps in validating Looker changes through the Looker UI. 
We execute lkml Validation directly in the Looker tool. Without properly validating our code, we can miss syntax errors that have widespread impacts across the Looker platform.
- Core and non-core dbt models changes: looks for changes that combine both core and non-core dbt model files, as the PR review process is not the same for these two file types.

See code [here.](files_types_combined_changes_check.py)

</details>


<details>
<summary> dbt_yml_column_definition.py </summary><p></p>

The `dbt_yml_column_definition.py` script ensures consistency between the columns defined in `.yml` files and the actual columns present in the corresponding snowflake tables, ensuring data model accuracy and maintainability.

**Validation Details:**
1. *Missing Columns in SQL Models*: checks if any columns defined in the `.yml` file are missing in the SQL model.
2. *Missing Columns in `.yml` Files*: checks if any columns present in the SQL model are not documented in the `.yml` file.


See code [here.](dbt_yml_column_definition.py)

</details>


## dbt Check Feedback

During the development process, you may find issues or possible improvements for the existing dbt Checks. If you have any feedback/suggestions to log, please do so on this [CI Check Feedback](https://docs.google.com/spreadsheets/d/1Vbs3v9BUFEOzLjAaxjRBnY_1ni_MLCWbE4cIWTm_0CA/edit?gid=0#gid=0) spreadsheet.
1. Use the dropdown in the `ci_test_name` column to select a given test
2. Add your name to the `owner` column
3. Add a `description` of the issue/improvement
4. Add a `link_to_example` displaying the issue/improvement

The remaining columns are for the Data Platform team to update. Once added, you can ping the @data-platform-oncall-engineers about the feedback!

## Conclusion

This directory serves as comprehensive documentation for dbt Checks. As a reminder, please do not hesitate to reach out to @data-platform-oncall-engineers if you have any questions, and your feedback is appreciated!
