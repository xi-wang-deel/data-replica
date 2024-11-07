# Formatting & Validation

SQL formatting standards are crucial for readability and consistency across database projects, enhancing maintainability and facilitating collaboration. Adherence to these standards streamlines code reviews and reduces the risk of errors.

## SQL Lint
Implementing a team-wide SQL linter for formatting ensures consistency and adherence to coding standards while streamlining collaboration and code reviews within the team. For example, when a developer submits SQL code, the linter automatically flags any deviations from the established formatting standards, such as inconsistent indentation or improper naming conventions. 

You can read more about specific Lint rules [here](https://github.com/letsdeel/data/blob/master/dbt/.sqlfluff). We utilize the code below to run the `sqlfluff` command locally and apply fixes before PR submission.
```
sqlfluff fix models/[path_to_model].sql --templater jinja
```

## SQL Format Guides
Below you can find a range of formatting guides. Please adhere to these during development within dbt.

<details>
<summary> Define a <code>schema</code> and <code>materialization</code> </summary>

While default values are available, explicitly defining the schema and materialization makes it easier to navigate the repository locally and understand the structure of each model.
</details>

<details>
<summary> Declare an env variable when applicable </summary>

In all directories (excluding `transformation`), we need to declare an environment variable:
- The analytics directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable
- The reporting directory requires the `SNOWFLAKE_ANALYTICS_DB` env variable
- The data_science directory requires the `SNOWFLAKE_DATA_SCIENCE_DB` env variable
- The outbound_integrations directory requires the `SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB` env variable
- The people_analytics directory new the `SNOWFLAKE_PEOPLE_ANALYTICS_DB` env variable
- The customer_analytics directory new the `SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB` env variable
- The transformation directory new the None
</details>

<details>
<summary> Utilize single quotes in <code>config</code> and <code>reference</code> blocks Naming </summary>

For consistency and easier navigation, ensure that all config and reference blocks use single quotes. The only exception to this rule is within post-hook configurations.
</details>

<details>
<summary> Column Naming </summary>

* Ambiguous field names such as `id`, `name`, `type` or `status` should be prefixed with what they identify.
  * Example: `user_id`, `user_name`, `user_type`, `user_status`
* Name surrogate key columns as `unique_key` for clarity and to distinguish them from natural keys.
* Name **boolean** columns with prefix `is_`, `has_`, or `was_`
  * Example: `is_active`, `has_hr_integration`
* Name **date** columns with proper suffix: `_date`, `_month`, etc.
  * Example: `expiration_date`, `activity_month`
* Name **timestamp** with suffix `_at`
  * Example: `created_at`
* Name **percentages** as `pct_`
  * Some time this can be as a dimensions in dbt, or as an aggregated percentage in Looker, both cases should follow this standard
  * Example: `pct_completion`, `pct_invoices_pending`
* Name **metrics** as the entity they represent. ONLY use aggregate prefixes within our BI layer.
  * Example:
    * In Snowflake, we may have a column for `contracts_active`
    * In Looker, we will create a dimension for `contracts_active` and a measure `sum_contracts_active` that sums the dimension over multiple rows.
  * Reason: We have to name dimensions and measures uniquely in Looker. We use dimensions to display a value at the table granularity, and we utilize measures to aggregate those fields by a specified type.
* Name **currency** for monetary values describing a currency, always append the currency. If the monetary value is without an append, it must be next to a `currency` column
  * Example: `revenue_usd`, `revenue_local`
* Name **ratios** to be explicit, always include counter and denominator 
  * Example: `contracts_per_organization`, `payslips_per_month`
* Name **columns that show the historical truth** with suffix `_on_date`
  * This is mostly relevant for models that measure activity over time. We will utilize this naming convention to differentiate between a column that measures activity on a specific date, versus a column measuring current state. 
  * Examples when to use: 
    * `has_active_contract_on_date` - returns `true` when an object has active contracts on a specific date
    * `is_contract_ended_on_date` - returns `true` on the specific date the contract was ended
  * Examples when **not** to use:
    * `is_deel_hr_enabled` - returns `true` if an organization currently has Deel HR enabled
</details>

<details>
<summary> Column Organization </summary>

To maintain a standard within models, it is easiest to utilize a team-wide column structure that is used by all models. The recommended order may not always be a perfect fit due to the nature of a model’s data. 

1. IDs 
2. Strings 
3. Numerics 
4. Booleans 
5. Dates 
6. Timestamps 
7. Semi-structured data

Notes: 
* Within each section above, calculated fields should be placed last
* A model with an output of under 10 columns does not need to follow these standards

</details>

<details>
<summary> Casting </summary>

* When applying `casting`, we utilize the `::` format
* Note, we need to break this standard when utilizing the `surrogate key` utility 
  * This is due to the utility using the `CAST AS` format
</details>

<details>
<summary> Parsing JSON </summary>

* It is imperative to parse JSON objects in the staging layer
* When we parse, we utilize the `json_column['object']` format
</details>

<details>
<summary> Formatting Strings </summary>

* Apply the `lower()` function to standardize keywords
* Apply the `trim()` function to remove extra whitespace from keywords
</details>

<details>
<summary> Filtering with Booleans </summary>

* When filtering by booleans, utilize `column = true` or `column = false`
* This is more readable and clear for which direction the field is being filtered
</details>

<details>
<summary> Handling Deleted Data </summary>

* It is a best practice to remove deleted data as far upstream as possible
  * We filter this data out in the `staging` layer
* We utilize Fivetran for ingesting our data, be mindful to filter for `_fivetran_deleted`
* In Postgres, we have the deleted_at timestamp on a number of source
  * Be mindful to review the source model and filter out deleted records as needed
</details>

<details>
<summary> Importing CTEs </summary>

* Segment your code into dedicated CTEs per source at the top of the model
  * This makes it very easy for a developer to understand what datasets contribute to a model
* Where performance allows, CTEs should perform a single, logical unit of work
* Use descriptive names for CTEs to clearly convey their purpose. e.g. prefer `user_events_filtered` over shorter alternatives like `events` or `user_events`. (they could be good model names, but do not describe a specific function or transformation)
* Apply filtering as early as possible in CTEs, so that we limit the amount of data we run transformations on
* In your importing CTEs, select only the columns you need
  * If you need more than 10 columns, just use `select *` 
* Comment about the purpose of each CTE and any nuances worth noting
* If CTEs are duplicated across models, extract them into separate intermediate models to avoid redundancy and promote reusability. Look for repeated logic that can be refactored into its own model

Example:
```sql
with user_events_filtered as (

    select
        event_id,
        user_id,
        event_name,
        event_created_at

    from {{ ref('events') }}

    where
        event_created_at >= '2022-01-01'
        and event_type = 'user'

),

active_users as (

    select
        user_id,
        user_email,
        user_country

    from {{ ref('users') }}

    where is_active = true

),

final as (

    select
        user_events_filtered.event_id,
        user_events_filtered.user_id,
        user_events_filtered.event_name,
        active_users.user_email,
        active_users.user_country,
        user_events_filtered.event_created_at

    from
        user_events_filtered
        inner join active_users
            on user_events_filtered.user_id = active_users.user_id

)

select *
from final

```
</details>

<details>
<summary> <code>final</code> CTEs </summary>

* Utilize a `final` CTE as the last CTE before you final `select` statement
* This helps with organization as well as troubleshooting
  * In the case that we have an error, we can swap CTE references and drill into the output of each piece of the code
</details>
  
<details>
<summary> Dynamic Column Definition </summary>

* It can be useful to leverage set values in dbt to dynamically create columns and avoid rewriting transformations multiple times. 
  * When we utilize this approach, we need to define all columns in the `final` CTE, without relying on dynamic column creation.
* Ensure that each column in the `final` CTE has a clear and explicit definition, so that downstream dependencies remain stable and predictable.
* An explicit column definition approach helps prevent issues from upstream changes that may not be reflected in dynamically generated columns.

❌ An example use case to avoid:
```
...
),

final as (
    select
        process_id,
        {% for status in status_values %}
            min(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_first_timestamp,
            max(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_last_timestamp
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from events
    group by 1
)

select * from final
```

✅ An example use case to follow:
```
...
),

events_enriched as (
    select
        process_id,
        {% for status in status_values %}
            min(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_first_timestamp,
            max(case when status = '{{ status }}' then created_at end) as {{ status | lower }}_last_timestamp
        {% if not loop.last %},{% endif %}
        {% endfor %}
    from events
    group by 1
),

final as ( -- utilizing a final CTE to define all dynamic columns
    select
        process_id,
        open_first_timestamp,
        open_last_timestamp,
        active_first_timestamp,
        active_last_timestamp,
        closed_first_timestamp,
        closed_last_timestamp
    from events_enriched
    group by 1
)

select * from final
```
</details>

<details>
<summary> Utilize Jinja for all model references </summary>

- Avoid hardcoded table, schema, and database names by using ref() and source() functions in Jinja.
- This ensures flexibility across environments (dev, staging, prod) and allows dbt to properly track dependencies, optimize build order, and generate accurate documentation.
- Wrapping your references in Jinja improves maintainability and reduces the risk of errors when models or tables change.
</details>

<details>
<summary> Commenting </summary>

* Add comments to explain complex concepts, reasons for filtering, nuances to the source data, etc.
  * Document your code under the assumption that someone else will be working with the model.
* Use `/* */`comment syntax
  * This allows single-line comments to naturally expand into multi-line comments without having to change their syntax.
 ```sql
/* Good */
        
-- Bad
        
/*  Good:  Lorem ipsum dolor sit amet, consectetur adipiscing elit,
    sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
    Dolor sed viverra ipsum nunc aliquet bibendum enim. */
        
-- Bad:  Lorem ipsum dolor sit amet, consectetur adipiscing elit,
-- sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
-- Dolor sed viverra ipsum nunc aliquet bibendum enim.

```

* Use Jinja comments `{# #}` for comments that should not be included in the compiled SQL.
```sql
  {# a comment #}
  {% for user in users %}
      ...
  {% endfor %}
```

</details>

<details>
<summary> Use EXISTS for set membership checks </summary>

* When checking whether a record exists in a set we use the EXISTS correlated subquery method.
  * Create a separate CTE for the set to check against
  * Alias the tables with a single character
  * Reference the single character alias in the correlated subquery
  * Use either `EXISTS` or `NOT EXISTS`
  * More details: https://docs.snowflake.com/en/sql-reference/operators-subquery#not-exists

* Good - Use EXISTS to check set membership

 ```sql
set_to_check as (

    select id
    from {{ ref('foo') }}

),

new_records as (

    select id
    from {{ ref('bar') }}

)

select n.id
from new_records as n
where not exists (
    select 1
    from set_to_check as s
    where s.id = s.id
)

```

* Bad - Using the IN operator can have high performance costs

```sql
set_to_check as (

    select id
    from {{ ref('foo') }}

),

new_records as (

    select id
    from {{ ref('bar') }}

)

select n.id
from new_records as n
where n.id not in (select id from set_to_check)
```

* Bad - Using JOIN filter has poor readability
```sql
set_to_check as (

    select id
    from {{ ref('foo') }}

),

new_records as (

    select id
    from {{ ref('bar') }}

)

select n.id
from new_records as n
left join set_to_check as s
    on n.id = s.id
where s.id is null
```

</details>



## Validation Checks

We maintain a wide range of standards for our dbt project, covering everything from YAML configurations and SQL syntax to modeling best practices. Manually reviewing each code change for compliance with these standards is highly challenging, so we implement automated validation checks to ensure key standards are consistently met.

Examples of these validation checks include:
- Ensuring all staging models have unique and not_null tests.
- Verifying that no analytics models source files directly, ensuring all sources are staged.
- Checking that no models use double quotes in configuration or reference blocks.

For more information you can find further details about our [dbt Validation Checks](../../../orchestration/dbt_test/README.md).
