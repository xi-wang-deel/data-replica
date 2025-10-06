# Documentation and Tests
## Documentation Types
### Model Descriptions

For each model, we need to create a description and assign a model owner in one of our `.yml` files. In the model description, make sure to touch on the purpose of the model, as well as any nuances to the model that another developer should understand before working with the dataset. Lastly, it is helpful to include context to a model's granularity. This can be as simple as declaring what a single row in the model represents.

There should be **one unique `.yml` file per `.sql` model**, storing all files in a single `_model_descriptions` subdirectory.

<details>
<summary> We have created a template version to apply to all model descriptions: </summary><p></p>
<pre>

    - name: [model_name]
      config:
        group: [group_name]
      description: |
        [Brief summary describing the purpose of the model, the granularity, as well as any nuances to the model. Always explain what a single row of the model represents]
</pre>

Notes:
- For <b>staging models</b>, it is extremely helpful to include a note about the Product/Development teams responsible for the production data.
- We store the dbt ownership in a [groups.yml](https://github.com/letsdeel/data/blob/master/dbt/models/groups.yml) file under the `dbt/models` directory. 
  - This is to reduce the number of models to update in the case we need to change the owner value.
</details>

### Field Descriptions

For data models, we need to maintain thorough documentation to provide context to specific fields and calculations. We organize this information in `.md` files, containing the string descriptions for all fields included in a given table. Our standard is that we document fields in the same directory that we perform the defining transformation.

When applicable, there should be **one unique `.md` file per `.sql` model**, storing all files in a single `_field_descriptions` subdirectory. Using a markdown file, we can leverage `doc blocks` and assign a description to a variable and reuse the same string in downstream `.yml` files.

<details>
<summary> <b>Descriptions should describe what is not obvious️❗</b> </summary><p></p>

* ❌ If the description of a column named `contract_activated_at` is "time at which the contract is activated", **it's not valuable**. 
* ✅ Think about the underlying meaning of columns, and explain unexpected behaviours. 
    * For example: `contract_created_at` = "Timestamp when the contract is activated. This generally happens after there have been two signatures from both parties (employer and employee), and can happen before the employee starts working. More detailed info here: "link") 

* **Tip:** include possible options for low cardinality field (or examples for high cardinality field).
    * E.g. `deel_region` = "Region of the accounts billing country, owned by RevOps - options here: [link to region mapping]" 
</details>

<details>
<summary> Field Documentation Example </summary><p></p>

Docs blocks are named [model_name]__[field_name]
```
#[model_name]

{% docs [model_name]__organization_name %}
Name of the organization.
{% enddocs %}
```
️❗ When we introduce a **new model** to a `docs.md` file, we should add the model name above the related columns as a **commented line** 

In a downstream staging file where alias `id` as `object_id`, you can apply the same variable description to the `.yml` file as such:
```
columns:
      - name: object_id
        description: |
          {{ doc("[source]_[table]__id") }}
```
</details>

<details>
<summary> Quick Documentation / DB Docs Tip ✏️ </summary><p></p>

We have all Postgres fields /descriptions available on [dbdocs.deel.network](https://dbdocs.deel.network/ ), and we should pass all source field descriptions into Snowflake. Keep in mind, we need to improve any descriptions that do not provide value in their current form.

You can also access the DEV team’s table documentation via Pycharm. See here for details on using Quick Documentation. 
1. In PyCharm, right-click on the table to find Quick Documentation.
    1. <img width="475" alt="Screenshot 2024-03-14 at 7 34 53 AM" src="https://github.com/letsdeel/data/assets/102390158/1e0946e6-6e60-44f2-8271-399aa436b0e0">

3. The comments & other auto-generated info about the table can be found in the popup window if you scroll down.
    1. <img width="621" alt="Screenshot 2024-03-14 at 7 35 07 AM" src="https://github.com/letsdeel/data/assets/102390158/20c84775-5a03-45e9-b833-ac44e4e73794">

</details>

<details>
<summary> Leverage common_fields.md </summary><p></p>

You can find the most commonly used generic fields across the project in [common_fields.md](../../../dbt/models/transformation/staging/_common_descriptions/common_fields.md) and use them to keep docs DRY.

</details>

### Source Documentation

For data sources in our RAW databases, we document them in `.yml` files within our dbt project. To keep our file tree navigable, we organize dbt source files by their schema in the staging directory. Each schema should have an independent source file to document the data sources that pertain to that schema in the native system.

These source files must follow the same naming convention as their schema and appear as so `_[schema]_sources.yml`. This will keep the source file at the top of the file tree per directory.

### Macro Documentation

We store and document macros within the `dbt/macros` directory of our dbt project. Within this directory, we group related macros into specific directories and store a single `_schema.yml` file per directory.

Within the `_schema.yml` file, it is imperative that you document the function / purpose of the macro and all arguments included in the macro definition.

<details>
<summary>Example</summary>

```
version: 2

macros:
  - name: cents_to_dollars
    description: A macro to convert cents to dollars.
    arguments:
      - name: column_name
        type: string
        description: The name of the column you want to convert.
      - name: precision
        type: integer
        description: Number of decimal places.
```
</details>

### Seed Documentation

We store seeds within the `dbt/data` directory and document them in `_schema.yml` and `_docs.md`.

<details>
<summary>Example</summary>

```
version: 2

seeds:
  - name: country_codes
    description: A mapping of two letter country codes to country names.
    columns:
      - name: country_code
        description: |
          {{ doc("country_codes__country_code") }}
        data_tests:
          - unique
          - not_null
      - name: country_name
        description: |
          {{ doc("country_codes__country_name") }}
```
</details>

### Snapshot Documentation
Snapshots should be documented in `dbt/snapshots/[schema]/[file_name].yml` per snapshot, such as  `dbt/snapshots/deel_mobility/applications.yml`.

All fields should be documented in a single `[file_name].md` file per snapshot, such as `applications.md`.

<details>
<summary>Example</summary>

```
version: 2

snapshots:
  - name: deel_mobility__applications_snapshot
    description: |
      Data Owner: [Data Owner], [Data Team Vertical]

      DEV Owner: [DEV Owner], [DEV Team]

      Model Description: This snapshot is for tracking historical logs from our deel_mobility.applications data source.

    columns:
      - name: id
        description: |
          {{ doc("deel_mobility_applications__id") }}
        data_tests:
          - unique:
              where: "dbt_valid_to is null"
          - not_null

      - name: profile_id
        description: |
          {{ doc("deel_mobility_profiles__profile_id") }}
```
</details>

## Testing

Basic assumptions should be tested as early as the staging files. Where the data can only have a certain set of values, have tests deployed for that. Tests should raise an error, or warning, if we receive unexpected values.

<details>
<summary> Severity </summary><p></p>

If the test should not block downstream execution, but still want to be warned about violations, configure the test to warn severity. (More on severity in the [docs](https://docs.getdbt.com/reference/resource-configs/severity).)

Example test from `withdrawal_notification.yml`:
```
- name: notification_type
        description: |
          The withdrawal notification type:
          * UPDATE - Payment provider submitted a payment update, usually the status.
          * RFI - Payment provider is requesting additional documents from the recipient to execute the payout.
        data_tests:
          - accepted_values:
              values: ['UPDATE', 'RFI']
              config:
                severity: warn
```
</details>

<details>
<summary> Standard Generic Tests </summary><p></p>

dbt has 4 in-house tests:
* `unique`: this test is added to a column to see if the value is unique 
  * Use this test on primary keys. 
* `not_null`: this test is added to a column to see if there are any nulls present.
  * Use this test on primary keys.
* `accepted_values`: this test will check a column has ONLY the specified values 
  * Use this test with warn severity, if a certain field can only contain a limited set of values.
* `relationships` (aka referential): this test will check a column has a correlated reference in a specific table/field 
  * Optionally, use this test if within the docs you see one table reference another. In the below example `withdrawalNotification.payment_id` references the `Payment` table.

Example
```
version: 2

models:
  - name: orders
    columns:
      - name: order_id
        data_tests:
          - unique
          - not_null
      - name: status
        data_tests:
          - accepted_values:
              values: ['placed', 'shipped', 'completed', 'returned']
      - name: customer_id
        data_tests:
          - relationships:
              to: ref('customers')
              field: id
```

In plain English, these tests translate to:
* `unique`: the `order_id` column in the `orders` model should be unique
* `not_null`: the `order_id` column in the `orders` model should not contain null values
* `accepted_values`: the `status` column in the `orders` should be one of `placed`, `shipped`, `completed`, or `returned`
* `relationships`: each `customer_id` in the orders model exists as an `id` in the `customers` table
</details>

<details>
<summary> Singular Tests </summary><p></p>

A singular test is a `.sql` file that is dedicated to a single purpose. This may include running against a specific model to confirm all values are positive.
```
select
    order_id,
    sum(amount) as total_amount
from {{ ref('fct_payments' )}}
group by 1
having not(total_amount >= 0)

```
This would return the records with negative, telling us there is an error in this table.
</details>


<details>
<summary> Custom Generic Tests </summary><p></p>

Custom Generic Tests can be set up to table a set up inputs and run some SQL to return an output representing errors in the database.

For example, you may want to test a model or number of models to see if the column “amount” is negative. Below, we have a generic test set up to perform a check on a model and column to see if any values are negative.
```
{% test warn_if_value_has_negatives(model, column_name) %}

    {{ config(severity = 'warn') }}

    with validation as (
        select
            {{ column_name }} as positive_values
        from {{ model }}
    ),

    validation_errors as (
        select
            positive_values
        from validation
        where positive_values < 0
    )

    select *
    from validation_errors
```
* If there are negative values, they are returned in the CTE “validation_errors”. 
* Tests return a number of violating records (failures), most often this is the count of rows returned by the test query. Therefore, in order for a test to pass, it must result in 0 rows. If the result has records, that test fails. 
* Severity: It's possible to configure tests to return warnings instead of errors, or to make the test status conditional on the number of failures returned. Maybe 1 duplicate record can count as a warning, but 10 duplicate records should count as an error.

To add this test to a column, you can simply specify the name of the test under the schema file.
```
- name: rate
  description: |
    {{ doc("api_forex__rate") }}
  data_tests:
    - warn_if_value_has_negatives
```
</details>

<details>
<summary> Data freshness </summary><p></p>

We can test data freshness on any models, including our data sources.

However, if we do so, it’s not enough to set the freshness threshold (e.g., 24 hours), we also have to specify which timestamp field should be used when doing this test, otherwise there will be no freshness test performed.

Example ([Source](https://docs.getdbt.com/docs/build/sources#declaring-source-freshness))
```
version: 2

sources:
  - name: jaffle_shop
    database: raw
    freshness: # default freshness
      warn_after: {count: 12, period: hour}
      error_after: {count: 24, period: hour}
    loaded_at_field: _etl_loaded_at

    tables:
      - name: orders
        freshness: # make this a little more strict
          warn_after: {count: 6, period: hour}
          error_after: {count: 12, period: hour}

      - name: customers # this will use the freshness defined above

      - name: product_skus
        freshness: null # do not check freshness for this table
```

* In the freshness block, one or both of `warn_after` and `error_after` can be provided. If neither is provided, then dbt will not calculate freshness snapshots for the tables in this source. 
* Additionally, the `loaded_at_field` is required to calculate freshness for a table. If a `loaded_at_field` is not provided, then dbt will not calculate freshness for the table.
</details>


### Where do we get alerted to test failures?

#### Default Slack Channel for All Test Failures
We have set up Slack alerting for dbt test failures, providing a convenient way to stay informed about data quality issues. This ensures that the right teams are promptly alerted to any test failures, enabling quick resolution and efficient debugging.

With this functionality, we output messaging to the [#data-pipeline-error-alerts](https://letsdeel.slack.com/archives/C06BXR86VJ7) channel in Slack. We have an internal On-Call Schedule that dedicates Analytics Engineers to coverage of the channel for a dedicated period. You can refer [here](https://docs.google.com/document/d/1GTLvFEx-prymYkuUtSZDWG0tsN8Hpcnf8RKMK2ig3JU/edit) for more context to this system.

<img width="974" alt="Screenshot 2024-03-14 at 7 35 18 AM" src="https://github.com/letsdeel/data/assets/102390158/5da8e353-e29c-4d9c-86a3-73472d6ed459">

#### Setting-up Custom Slack Channels for Test Warnings
We have the capability to re-route DBT Tests to custom Slack channels if their severity is set to _warn_. This configuration can be set-up under the `meta` parameter at model-level as follows: 

```
{{ config(
    severity = 'warn',
    meta = {'slack_channel_id': 'C07K2U9SP2N'}
) }}
```

This can also be set-up within the model YML as follows: 

```
- name: contract_id
  description: |
    {{ doc("stg_deel_public__contract__contract_id") }}
  data_tests:
    - unique:
        error_if: '>=100'
        meta: {'slack_channel_id': 'C07K2U9SP2N'}
```

After setting this configuration, **make sure that Airflow Integration is enabled** for your specified Slack channel. 
You can find this under the "Integrations" tab in the channel's settings.

These alerts will then be sent to the specified Slack channel **only if they are warnings**, not errors. All error messages will be sent to the [#data-pipeline-error-alerts](https://letsdeel.slack.com/archives/C06BXR86VJ7) channel.
Note that tests without a slack channel specified will be sent to the [#data-pipeline-error-alerts](https://letsdeel.slack.com/archives/C06BXR86VJ7) whether they are errors or warnings.

In the last example given, the `error_if` configuration ensures that if there are less than 100 violating results, the test will only return a warning, in which case the message will be sent to the specified Slack channel.
If there are 100 or more violating results, the test will return an error, and the message will be sent to _#data-pipeline-error-alerts_. 


## Custom CI Impact Analysis
Testing is a critical part of the development process, especially when dealing with key metrics that are widely used across the company. These metrics must be thoroughly validated and reviewed before any code changes are merged into production to ensure data consistency and accuracy. To streamline this process, we’ve implemented a CI testing system that automates the comparison of aggregate metrics between the production and PR databases. This allows us to catch discrepancies early by flagging any misalignments prior to merging code changes.

Rather than applying this testing to every table, we focus on the most crucial reports and metrics that require validation to ensure the highest impact and reliability.

In this system, aggregate testing runs automatically during development. After a dbt build, queries compare production and PR databases, logging and flagging changes for review.

Below, we’ll outline the configuration process and provide an example of the output.

### Configuration
To configure a model for the CI Impact Analysis, you need to navigate to a model.yml file and add the following property:
```
version: 2
models:
  - name: model_name
    config:
      group: group_name
    meta:
      impact_analysis_arguments: {
        dimension: "column_name",
        date_field: "column_name",
        metrics: {
          column_name: "aggregation_type"
        }
        thresholds: {
          column_name: 100
        }
      }
```
* `dimension` - this column will be utilized to group the aggregated metrics and join between DB outputs
  * There can only be a single dimension field entered
* `date_field` - this column is used to truncate to month and filter for the last 6 completed months
  * This field needs to handle casting to `::date`, this cannot be a string format
* `metrics` - this is a dictionary of columns and aggregation, utilized with a for loop to aggregate key KPIs 
  * For the metrics argument, you can specify `all_numeric_columns: "[aggregation_type]"` to apply a single aggregation type to all qualified columns of type `float` or `number`. See example below for more details on this approach.
* `thresholds` - this is an optional arguemnt, contains a dictionary of columns and threshold value, utilized to filter the final output
  * In the final comparison output, we will only consider a different above this threshold value, using abs()

#### Config Considerations
* ALL columns used as arguments above, must exist on the `model.yml` file
* `dimension`, `date_field`, and `metrics` are required arguments for all configs
* We support the following `aggregation_types`: [`sum`, `count_distinct`, `count`, `average`, `min`, `max`, `mean`, `median`]
* All threshold arguments should be convertable to a numeric type
* We will utilize a dependency mapping to execute the impact analysis check, meaning a change on a parent node will trigger the testing on the child node during CI
* We validate the testing configuration during CI, however you can run this check using the [local test suite](../../../orchestration/local_test_suite/README.md)
  * `run_local_tests --parse`


### Example Implementation / Output
<details>
<summary> Testing specific metrics on <code>fact_revenues_base</code> </summary><p></p>

In this example, we want to test key metrics on the revenue table that feeds various other downstream models. In order to do this, we add the following `meta` arguments to the model's `.yml` file. In this process:
1. We are defining `business_unit` as the column to group by
2. We will loop through the metrics dictionary to aggregate `sum(revenue_in_usd)`, `count(distinct organization_id)`, and `count(distinct contract_id)`
3. The `revenue_date` field is used to filter down to only revenue records in the last 6 completed months.
```
version: 2
models:
  - name: fact_revenues_base
    config:
      group: revenue
    meta:
      impact_analysis_arguments: {
        dimension: "business_unit",
        date_field: "revenue_date",
        metrics: {
          revenue_in_usd: "sum",
          organization_id: "count_distinct",
          contract_id: "count_distinct",
        }
      }
```

The compiled version of the query is as follows:
```
select
    coalesce(business_unit, 'no_dimension_value') as business_unit,
    round(sum(revenue_in_usd), 0) as [old/new]_revenue_in_usd,
    round(count(distinct organization_id), 0) as [old/new]_organization_id,
    round(count(distinct contract_id), 0) as [old/new]_contract_id
from [PR/production]_transformation.revenue.fact_revenues_base
where 
    revenue_date::date >= date_trunc('month', current_date) - interval '7 months'
    and revenue_date::date < date_trunc('month', current_date)
group by 1
```

This is queried against production and the current PR DB (old vs new) to then output a metric comparison in the case that there are difference.
* A PR message is sent with the column summary
  * <img width="852" alt="Screenshot 2024-09-04 at 4 14 38 PM" src="https://github.com/user-attachments/assets/08d1bdc3-5408-4bcd-a584-d63d4a8a1e61">

* We also record a detailed log with value difference per column.
  * <img width="554" alt="Screenshot 2024-09-04 at 3 56 39 PM" src="https://github.com/user-attachments/assets/6781fdcf-c290-44c6-98d7-7ea6c29bb5bc">

</details>

<details>
<summary> Testing all qualified metrics on <code>fact_organization_product_monthly</code> </summary><p></p>

In this process, we want to validate all existing KPIs on our widely utilize metrics model. For this case, we do not want to maintain a dictionary of a continuously growing metrics list, so instead we use a `all_numeric_columns` key within the metrics dictionary. This argument will then attempt to validate an aggregation for all matching columns with type `float` or `number`.
```
version: 2
models:
  - name: fact_organization_product_monthly
    config:
      group: data_platform
    meta:
      impact_analysis_arguments: {
        dimension: "reporting_month",
        date_field: "reporting_month",
        metrics: {
          all_numeric_columns: "sum",
        }
      }
```
With this configuration, we are running the same validation checks. The only difference is we can handle all columns of a certain type and apply a standard aggregation.
* This example outputs a message summarizing all column comparisons
  * <img width="853" alt="Screenshot 2024-09-04 at 4 14 53 PM" src="https://github.com/user-attachments/assets/261c64b3-336a-4301-b772-b85e9cebef4a">

* The log results then display the value difference per column compared
  * <img width="671" alt="Screenshot 2024-09-04 at 3 56 50 PM" src="https://github.com/user-attachments/assets/7a059070-ea71-4067-a5f1-7dcaee0dc33e">

</details>

See `run impact analysis` details [here](../../../orchestration/dbt_test/README.md) for more info about the testing procedure and configs validation check.

If you have any questions about implementation or issues with the CI step, don't hesitate to reach out the @data-platform-oncall-engineers. For any feedback/suggestions, please log them on the [CI Check Feedback](https://docs.google.com/spreadsheets/d/1Vbs3v9BUFEOzLjAaxjRBnY_1ni_MLCWbE4cIWTm_0CA/edit?gid=0#gid=0) spreadsheet, under the `run impact analysis` test name.
