# generate_stg_files

## Context  
`generate_stg_files` is a utility script designed to streamline the creation of staging files in a dbt project. It generates `sql`, `yml`, and `md` files based on input configurations, adhering to predefined templates based on our internal dbt standards.

Demo Video 🎦: [generate_stg_files Demo Video](https://drive.google.com/file/d/1SoroP1SsfiXoYqzNu1yqaAybP7fOTZZK/view?usp=sharing)

## Technical Details  

### Procedure  
1. Parse the input configuration file to identify the tables to be staged.
2. Query Snowflake Information Schema for all available columns per table.
   1. For sources from the Deel Database, we will use column descriptions available.
   2. Order column by data type and place in dedicated categories.
3. Use templates to generate corresponding `sql`, `yml`, and `md` files. 
   1. Generate files where filepaths do not exist.
   2. Generate new sources file or append new sources to existing file. 

### Templates  
- [SQL Template](templates/template_stg_sql.sql): Defines the standard structure for `sql` files, categorizing columns by data type.  
- [YAML Template](templates/template_stg_yml.yml): Provides a consistent format for defining table descriptions and column metadata.
- [MD Template](templates/template_stg_md.md): Provides a consistent format for defining field descriptions, utilizing TBD as a default value.
- [Source Template](templates/template_sources.yml): Provides a consistent format for defining dbt source tables.

### Considerations
- We **do not currently support adding `unique` and `not_null` testing** by default. 
- We **do not overwrite** existing model files (`sql`, `yml`, `md`), rather warn the user.
- We **only support automated field descriptions for the Deel DB** in Postgres.

## Local Usage  

### Requirements
- Install the new command by running `pip install -e .` from the `/data` directory in the project CLI
- We require a user to have a predefined `.env` file containing their Snowflake Credentials. 
  - This file is part of the **makefile** setup, you can use the following command to establish your local environment and configurations:
    - `make venv-setup && make setup-env-vars && source ~/.zshrc`

### Configuration File  
To stage a new set of sources, a user must define a configuration file with the required arguments used by the script. The structure of the file is as follows:
```
dbt_group: 'string'               # The dbt group associated with the models (ie. payments).
target_schema: 'string'           # The target schema where the models will be created (ie. deel_payments).
model_tag: 'string'               # Tags to associate with the generated models (ie. daily, hourly).
sources: [                        # A list of fully qualified table names to be staged (ie. 'raw.deel_payments.payment_listings').
      'database.schema.table',
      'database.schema.table'
   ]
filter_fivetran_deleted: true    # Boolean option, if TRUE we will include a WHERE clause to remove Fivetran Deletes.
```
Users can find the team-wide config file here, [generate_stg_files_config.yml](generate_stg_files/generate_stg_files_config.yml).

### Generating Files
From the `data/` directory, run the `generate_stg_files` command to build the designated files.

### Post Generation Build  
1. After a user executes the command and generates all necessary files, the next step is to add the new files to Git
2. Next, a user can build all dbt models to confirm no issues
   1. Note, the [run_dbt_nodes](../run_dbt_nodes_pkg/README.md) is a great command for building a large number of modified model locally
3. Validate the generated files by running `run_local_tests`
   1. Review SQL Fluff
   2. Review dbt checks

## Example Inputs/Outputs
Below is an example implementation using three new sources from the `deel_payments` schema within the `RAW` database in Snowflake.

The initial step is to enter each argument within the config file:
```
dbt_group: 'payments'
target_schema: 'deel_payments' created.
model_tag: 'hourly'
sources: [
  'raw.deel_payments.payment_limits',
  'raw.deel_payments.bank_holidays'
filter_fivetran_deleted: true
```
 
After our config is set we can execute the script within the CLI to execute the following output per files. The example output below contains 1/3 sources (`payment_limits`):

<details>
<summary> A <code>SQL</code> files containing ordered columns from the <code>raw.deel_payments tables</code></summary><p></p>

```
-- stg_deel_payments__payment_limits

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        provider,
        id,
        provider_subtype,

        -- Strings
        interval,
        limit_currency,
        limited_currency,
        limit_direction,
        country,
        limit_type,

        -- Numerics
        limit_amount,
        buffer_amount,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        deleted_at,
        _fivetran_synced,
        updated_at

    from {{ source('deel_payments', 'payment_limits') }}
    where _fivetran_deleted = false    
)

select *
from final

```
</details>

<details>
<summary> A <code>YML</code> file containing group assignment, model description, and field descriptions</summary><p></p>

```
version: 2

models:
  - name: stg_deel_payments__payment_limits
    config:
      group: payments
    description: |
      This staging file is for preparing the raw.deel_payments.payment_limits source for downstream data modeling.
    columns:
      - name: provider
        description: |
          {{ doc("stg_deel_payments__payment_limits__provider") }}
      
      - name: id
        description: |
          {{ doc("stg_deel_payments__payment_limits__id") }}
      
      - name: provider_subtype
        description: |
          {{ doc("stg_deel_payments__payment_limits__provider_subtype") }}
      
      - name: interval
        description: |
          {{ doc("stg_deel_payments__payment_limits__interval") }}
      
      - name: limit_currency
        description: |
          {{ doc("stg_deel_payments__payment_limits__limit_currency") }}
      
      - name: limited_currency
        description: |
          {{ doc("stg_deel_payments__payment_limits__limited_currency") }}
      
      - name: limit_direction
        description: |
          {{ doc("stg_deel_payments__payment_limits__limit_direction") }}
      
      - name: country
        description: |
          {{ doc("stg_deel_payments__payment_limits__country") }}
      
      - name: limit_type
        description: |
          {{ doc("stg_deel_payments__payment_limits__limit_type") }}
      
      - name: limit_amount
        description: |
          {{ doc("stg_deel_payments__payment_limits__limit_amount") }}
      
      - name: buffer_amount
        description: |
          {{ doc("stg_deel_payments__payment_limits__buffer_amount") }}
      
      - name: _fivetran_deleted
        description: |
          {{ doc("stg_deel_payments__payment_limits___fivetran_deleted") }}
      
      - name: created_at
        description: |
          {{ doc("stg_deel_payments__payment_limits__created_at") }}
      
      - name: deleted_at
        description: |
          {{ doc("stg_deel_payments__payment_limits__deleted_at") }}
      
      - name: _fivetran_synced
        description: |
          {{ doc("stg_deel_payments__payment_limits___fivetran_synced") }}
      
      - name: updated_at
        description: |
          {{ doc("stg_deel_payments__payment_limits__updated_at") }}
      
```
</details>

<details>
<summary> A <code>MD</code> file containing group assignment, model description, and field descriptions</summary><p></p>

```
# stg_deel_payments__payment_limits

{% docs stg_deel_payments__payment_limits__provider %}
The provider in which the payment limit is applied for. Provider's limits do not stack, meaning if you have a profile that's withdrawing for the same country via different methods, the limits are applied for providers separately and are not aggregated.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__id %}
Standard auto incrementing identifier.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__provider_subtype %}
The secondary type for a payment limit. Only applied when a payment has different limits for the same currency, country, provider, type and interval. If null the limit applies for any method subtype
{% enddocs %}

{% docs stg_deel_payments__payment_limits__interval %}
The type of the interval indicating the granularity of the limit.
TRANSACTION - cant exceed the limit for a single transaction.
DAY - cant exceed the limit during an interval of a day.
MONTH - cant exceed the limit during an interval of a month.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__limit_currency %}
Currency in which the `limit_amount` and `buffer_amount` are denominated in.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__limited_currency %}
The currency for which limit should be applied for. If this is NULL the limit will be applied for all currencies.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__limit_direction %}
Direction of the limit. Lower limits should always be of type `BLOCK`, be of interval `TRANSACTION` and have a `buffer_amount` lower or equal to the `limit_amount`.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__country %}
The country in which the payment limit is applied for. If null the limit applies for all countries
{% enddocs %}

{% docs stg_deel_payments__payment_limits__limit_type %}
The action required for the payment limit:
BLOCK - blocks a payment from being made if the limit is exceeded.
RFI - sends an email to fintech ops as they need to initiate the process of request for more information from the contractor as the payment providers require more information to perform the payment, it usually means the payment will be delayed.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__limit_amount %}
The amount of money limited to be transferred in the currency specified by the limit_currency column.
{% enddocs %}

{% docs stg_deel_payments__payment_limits__buffer_amount %}
The limit amount displayed for the user. It is different from the limit_amount since fx rates can change during operations.
{% enddocs %}

{% docs stg_deel_payments__payment_limits___fivetran_deleted %}
TBD
{% enddocs %}

{% docs stg_deel_payments__payment_limits__created_at %}
TBD
{% enddocs %}

{% docs stg_deel_payments__payment_limits__deleted_at %}
TBD
{% enddocs %}

{% docs stg_deel_payments__payment_limits___fivetran_synced %}
TBD
{% enddocs %}

{% docs stg_deel_payments__payment_limits__updated_at %}
TBD
{% enddocs %}

```
</details>

<details>
<summary> A <code>_sources.yml</code> file appending the new source value to the bottom of the existing file</summary><p></p>

```
version: 2

sources:
  - name: deel_payments
    database: raw
    tables:
      - name: method
      - name: transaction
      - name: payment
      - name: withdrawalnotification
      - name: method_validations
      - name: provider_settings
      - name: payment_limits
      
```
</details>
