# Project & Model Structure

# Project Structure

By instituting structured standards and patterns within our project, we streamline the organization and standardization of our data teams' efforts. See how we structure the files, folders, and models for our three primary layers in the models directory, which build on each other:
1. `Staging` (in transformation) - creating our atoms, our initial modular building blocks, from source data or snapshots
Because they have a 1-to-1 relationship with sources/snapshots their structure should be the same, for easier navigation. 
2. `Intermediate` (in transformation) - stacking layers of logic with clear and specific purposes to prepare our staging models to join into the entities we want. See more on fact/dim tables and how they relate to intermediate models with the int_ prefix. 
3. `Marts` (in analytics) - bringing together our modular pieces into a wide, rich vision of the entities our company cares about

<details>
<summary> See example file tree of project and file organization </summary>

```
- data
   - us_states.csv
- macros
   - _schema.yml
   - convert_to_full_dayname.sql
- models
   - analytics
    - marts
      - fintech
        - payments
          - _field_descriptions
            - payments.md
            - withdrawal_notifications.md
            - withdrawals.md
          - _model_descriptions
            - payments.yml    
            - withdrawal_notifications.yml  
            - withdrawals.yml
          - payments.sql
          - withdrawal_notifications.sql
          - withdrawals.sql
  - transformation
    - intermediate
      - fintech
        - payments
          - _field_descriptions
            - fact_payments.md
            - fact_withdrawal_notifications.md
            - fact_withdrawals.md
          - _model_descriptions
            - fact_payments.yml     
            - fact_withdrawal_notifications.yml
            - fact_withdrawals.yml              
          - fact_payments.sql
          - fact_withdrawal_notifications.sql
          - fact_withdrawals.sql
        - treasury
          - _field_descriptions
            - int_forex.md
          - _model_descriptions
            - int_forex.yml         
          - int_forex.sql
    - staging
      - api
        - _field_descriptions
          - stg_api__forex.md
        - _model_descriptions
          - stg_api__forex.yml
        - stg_api__forex.sql
      - deel_payments
        - _field_descriptions
          - stg_deel_payments__withdrawal_notification.md
          - stg_deel_payments__payment.md
        - _model_descriptions
          - stg_deel_payments__withdrawal_notification.yml
          - stg_deel_payments__payment.yml          
        - stg_deel_payments__payment.sql
        - stg_deel_payments__withdrawal_notification.sql
      - deel_public
        - _field_descriptions
          - stg_deel_public__withdrawal.md
        - _model_descriptions
          - stg_deel_public__withdrawal.yml     
        - stg_deel_public__withdrawal.sql
- snapshots
  - deel_payments
    - _field_descriptions
      - payment.md
      - withdrawal_notification.md      
    - _model_descriptions
      - payment.yml
      - withdrawal_notification.yml
    - payment.sql
    - withdrawal_notification.sql
  - deel_public
    - _field_descriptions
      - withdrawal.md
    - _model_descriptions
      - withdrawal.yml
    - withdrawal.sql
```
</details>


**Data lineage** provides a holistic view of how data moves through an organization, where it’s transformed and consumed. We have a standard flow for dbt modeling, in which we only reference a source one time - in a snapshot or staging model (see below sections for more info on each model type).

End-to-end date source should follow this flow, where (parenthesis) denote optional layers:
```
source → (snapshot) → (base) → staging → (intermediate) → mart → (exposures)
```
*Note that snapshots are an extension of the source, rather than a basis for modeling.*

# Model Referencing Standards
To maintain consistency and ensure that models are referenced correctly within the dbt project, the following guidelines must be adhered to when referencing models across different directories and databases:

1. `transformation` can reference `transformation`, `raw`, and shared DBs
   1. This ensures that transformations are based on raw data and other processed data within the same scope.
2. `analytics` can reference `analytics` and `transformation`
   1. This allows analytics to be built on top of processed data or further refined analytics.
3. `outbound_integrations` can reference `outbound_integrations`, `reporting`, `analytics`, and `transformation`
   1. We do NOT want to reference these models back in our analytics modeling.
4. `data_science` can reference `data_science`, `reporting`, `analytics`, and `transformation`
5. `reporting` can reference `reporting`, `analytics`, and `transformation`
6. `people_analytics` can reference `people_analytics`, `analytics`, and `transformation`


Note: If a model needs to be moved between directories, ensure that all references to this model are updated accordingly to avoid broken dependencies.

# Directory and Schema Structure
We store our dbt models in a primary directory: `staging`, `intermediate`, `marts`. Within these directories, we store models by either the source schema or the business domain that the analytics covers. 

In the `staging` directory, we store models by `source`. 
* If you have a new source dataset coming from a new schema, ie `raw.deel_new_product.applications`, we will expect a new directory and schema to align with this new source schema.
* All staging directories need to align with the schema naming convention that the models are materialized under.

In the `intermediate` and `marts` layers, we store models by `business domain`.
* For example, API and Integrations datasets may come from various staging directories, mirroring our Postgres connection. However, we group them together in a single connectivity directory, and a single connectivity schema. 
* This grouping in our analytical layers enables us to better assign [CODEOWNERS](https://github.com/letsdeel/data/blob/master/CODEOWNERS) per business domain.

## Directory and Schema Validation
In order to maintain a well organized Snowflake DB, we have CI testing to validate directory/schema definitions during the development phase. 

During the CI workflow, we execute a step, `test schemas`, executing [`dbt-schema-test.py`](https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/dbt_schema_test.py) which validated against a CSV of defined combinations of directory and schema that are permitted within the `TRANSFORMATION` and `ANALYTICS` databases. We store these possible combinations on the [`schema_structure.csv`](https://github.com/letsdeel/data/blob/master/orchestration/dbt_test/schema_structure.csv) file within our project. 

In the case that you have a new directory/schema to add to the defined list, please feel free to prepare the change on your existing PR and submit for review from a member of the @data-platform-oncall-engineers.

# dbt Model Deprecation

This outlines the standard process for deprecating models in dbt.

## Deprecation Steps

1. **Relocate the Model:**
   1. Move the deprecated model to the `_deprecated` subdirectory within the parent directory (`transformation`, `analytics`, `outbound_integrations`, etc.)
2. **Update Model Configuration:**
   1. Add the following flag to the model's config block:
     ```yaml
       enabled = False
     ```
   1. Note: This configuration will result in the deletion of the corresponding table in Snowflake.
3. **Dependency Check:**
   1. Before proceeding with deprecation, confirm that there are no:
      1. Downstream dbt dependencies
      2. Looker dependencies
4. **Looker Update (if applicable):**
   1. If Looker dependencies exist, update Content Validator to remove deprecated content.

## Important Considerations

* Ensure all stakeholders are informed about the model deprecation.
* Document the reason for deprecation and any alternative models or data sources that replace the deprecated model.
* Consider setting up a transition period where both the old and new models coexist before full deprecation.

# Model Types
## [Staging](https://docs.getdbt.com/guides/best-practices/how-we-structure/2-staging)
> Throughout this guide, we'll emphasize the importance of thinking modularly when working with dbt. We'll consider our data pipeline in terms of distinct layers, each building upon the previous one to create increasingly refined and useful outputs. The staging layer is the first step in this process, where we take the raw data from our source systems and apply initial transformations and cleaning steps. This prepares the data for further processing in the intermediate and mart layers, where it will be combined and aggregated to create the final tables and views used by our end users and applications.

We use staging files to prepare source data for further transformation needs. This model should always be based on the source data table to ensure that we are using non-transformed data as a starting layer. Simple column transformations are performed on this layer, such as aliasing, casting, extracting JSON values, etc.

<details>
<summary>See Staging Template</summary><p></p>
<pre>

    -- model_name.sql
    
    {{
      config(
        materialized = 'view',
        schema = '[schema]',
        tags = ['']
      )
    }}
    
    with final as (
            select
                -- IDs
                -- Strings
                -- Numerics
                -- Booleans
                -- Dates
                -- Timestamps
                -- Semi-structured data
            from
                {{ source([schema], [entity]) }}
    where _fivetran_deleted = false
    -- note to check for deleted_at records and remove these as well
    )
    
    select *
    from final
</pre>
</details>

### Recommendations

<details>
<summary> ✅ Store by source <code>transformation/staging/[schema]</code> and name using <code>stg_[schema]__[entity]s.sql</code> </summary><p></p>

If we break things up by business too early, we risk having overlap as we see in the example of transaction tables:
  * We have two of the following PostgreSQL tables:
    * `public.transaction`,
    * `payments.Transaction`.
  * If we use the naming convention above, we can make it unambiguous which one is which. A better standard is to pass the source schema into the file name:
    * `stg_deel_public__transaction`,
    * `stg_deel_payments__transaction`.

 Use the `deel_` **prefix** for PostreSQL tables to be future-proof. However, for sources that DON’T exist in PostreSQL, we **postfix** the name with `_deel`. 
  * This standard has two benefits:
    * First, this disambiguates cases when the schema name would coincide with one of our PostgreSQL schemas. 
      * For example, let’s say in the future we introduce a schema into PostgreSQL called `jira`. We already have a `jira` source, so with the above, we have a way to differentiate them:
        * `deel.jira.[entity]` will have a model called: `stg_deel_jira__[entity]`, while
        * `[entity]` from `jira` source will have a model: `stg_jira_deel__[entity]`. 
    * Second, this standard helps future proof around acquisitions and bringing other company data sources into our project. 
      * For example, we bought Legalpad onboard, along with their own data sources. 
        * If Legalpad has a JIRA source, we would need a way to differentiate between Deel’s JIRA data and Legalpad’s JIRA data. 
          * Legalpad would name their model `stg_jira_legalpad__[entity]`
          * Deel will name their model `stg_jira_deel__[entity]`
</details>

<details>
<summary> ✅ Staging models must be a 1:1 relationship with the source </summary><p></p>

* This is not a place for large scale transformations. The alterations made in this file should be focused around areas like:
  * Renaming
  * Type casting
  * Basic computations (e.g. cents to dollars)
  * Categorizing (using conditional logic to group values into buckets or booleans)
* If you need to perform a JOIN in order to stage a dataset, see below for details on [Base]((../documents/project_and_model_structure.md#base)) files
</details>

<details>
<summary> ✅ Set the materialization of the model to view </summary><p></p>

* Any downstream model referencing our staging models will always get the freshest data.
* These are not intended for data consumers to query, so there is no need to store these as tables in the database.
</details>

<details>
<summary> ✅ Document fields </summary><p></p>

* Staging files should have a dedicated `[model_name].yml` file.
* We should document all fields from the staging file in a single `[model_name].md` file.
</details>

<details>
<summary> ✅ Add unique and not_null tests </summary><p></p>

* The staging layer is the best layer to test simple data validation against our source data.
  * Ensure `unique` and `not_null` tests are included.
  * If the source data doesn't come with a unique primary key, use the `dbt_utils.generate_surrogate_key` macro.
</details>



<details>
<summary> ❌ Performing joins or aggregations in a staging file </summary><p></p>

* The purpose of the staging layer is to prepare our individual source data for further use downstream.
* Performing joins and aggregations can remove the access to source data, which we need to build further models.
</details>

## [Intermediate](https://docs.getdbt.com/guides/best-practices/how-we-structure/3-intermediate)
> In the process of building our data products, we'll create intermediate tables that sit between the staging layer and the mart layer. These tables will contain data that has been transformed and aggregated from the raw data in the staging layer, but is not yet in its final form for consumption in the mart layer. The intermediate tables serve specific purposes and are designed to support the creation of the final tables and views in the mart layer that will be used by end users and applications.

We utilize intermediate files as a layer between our staging files, and our final data marts. This is where we perform heavy transformation and isolate complex transformations.

<details>
<summary>See Intermediate Template</summary><p></p>
<pre>

    -- model_name.sql
    
    {{
      config(
        materialized = '',
        unique_key = '',
        schema = '',
        tags = ['']
      )
    }}
    
    select
        -- IDs
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        {{ ref('stg_[schema]__[entity]s') }}
</pre>
</details>


### Recommendations

<details>
<summary> ✅ Store by business need, <code>transformation/intermediate/[domain]</code> </summary><p></p>

* This layer is for shaping sources or multiple sources of data to provide a business driven solution. Grouping these by business provides organization based on functionality / purpose.
</details>

<details>
<summary> ✅ Name models by entity and verb if applicable, <code>int_[entity]s_[verb]s.sql</code> </summary><p></p>

* The best guiding principle is to think about verbs (e.g. `pivoted`, `aggregated_to_user`,  `joined`, `fanned_out_by_quantity`, `funnel_created`, etc.) in the intermediate layer.
</details>

<details>
<summary> ✅ Modeling different granularity levels </summary><p></p>

* Intermediate models are a good place for data sources to be aggregated and remodeled to a specific granularity.
</details>

<details>
<summary> ✅ Isolating complex operations </summary><p></p>

* Moving complex logic to a dedicated model will provide a location for troubleshooting and debugging issues with implementation.
* This also enables data marts to reference complex intermediate models, in a more clean and organized manner.
</details>

<details>
<summary>  ❌ Don't expose to end users </summary><p></p>

* These models are not intended to output to analytical tools, so these should be placed on the transformation layer.
* The intermediate layer is intended for data transformations, it is not until we create marts that end user design is considered. 
</details>

## [Marts](https://docs.getdbt.com/guides/best-practices/how-we-structure/4-marts)
> The mart layer is where we bring together the data from the staging and intermediate layers to create tables and views that represent specific entities or concepts at their unique level of granularity. We often refer to this as the entity layer or concept layer to emphasize that each mart is designed to capture a distinct unit of information or idea. The mart layer is the final layer in our data pipeline, where the data is fully processed and ready for consumption by end users and applications.

Data marts are the final layer for our infrastructure. This is where we store our joined/enriched data sets that are ready for consumption by the end user. We store these tables in analytics to be used for Looker Explores, as well as external teams that query the snowflake database.

<details>
<summary>See Mart Template</summary><p></p>
<pre>

    -- model_name.sql
    
    {{
      config(
        materialized = '',
        unique_key = '',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        schema = '',
        tags = ['', '', '']
      )
    }}
    
    with main_int as (
        select *
        from {{ ref('int_[entity]s') }}
    ),
    
    joined_int as (
        select *
        from {{ ref('int_[entity]s') }}
    )
    
    select
        -- IDs
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        main_int as m
        left join joined_int as j
            on j.abc = m.abc
</pre>
</details>

### Recommendations

<details>
<summary>✅ Group by department or area of concern</summary><p></p>

* We are no longer concerned around presenting the source to the end user.
</details>

<details>
<summary>✅ Name files by entity</summary><p></p>

* Use plain English to name the file based on the concept that forms the grain of the mart `customers` and `orders`.
</details>

<details>
<summary>✅ Materialized as tables or incremental models</summary><p></p>

* We exposed these models to the end user, so it is likely that they may be queried frequently. For this reason, it is best to materialize these models as tables. Once the table takes too long to build and is slowing down your runs, [configure it as an incremental model](https://docs.getdbt.com/docs/build/incremental-models)
</details>

<details>
<summary>✅ Wide and denormalized</summary><p></p>

* Unlike old school warehousing, in the modern data stack storage is cheap and it’s compute that is expensive and must be prioritized as such, packing these into very wide denormalized concepts that can provide everything somebody needs about a concept as a goal.
</details>

<details>
<summary>❌ Build the same concept differently for different teams</summary><p></p>

* `finance_orders` and `marketing_orders` is typically considered an anti-pattern. There are exceptions, however the key is to clearly distinguish between the purpose/meaning of each model.
</details>

<details>
<summary>❌ Too many joins in one mart</summary><p></p>

* The goal here to limit complexity, what defines “too many” can vary.
* Having 8 simple joins could be okay, while 4 complex joins could be computationally heavy.
* While this isn’t a hard rule, if you’re bringing together more than 4 or 5 concepts to create your mart, you may benefit from adding some intermediate models for added clarity.
</details>


## [Base](https://docs.getdbt.com/best-practices/how-we-structure/2-staging#staging-other-considerations)
> Base models in dbt represent the foundational layer of transformed data. These models are typically derived from raw data sources and undergo initial cleaning, transformation, and structuring. Base models serve as the starting point for building more complex analytics models and are usually stored in the model's directory within your dbt project.

Sometimes, in order to maintain a clean and DRY staging layer we do need to implement some joins or union two symmetrical sources to create a solid concept for our building blocks. In these cases, we recommend creating a sub-directory in the staging directory for the source system in question and building base models.

<details>
<summary>See Base Template</summary><p></p>
<pre>

    -- model_name.sql
    
    {{
      config(
        materialized = 'view',
        schema = 'schema',
        tags = ['']
      )
    }}
    
    with source_object as (
        select *
        from {{ source('[schema]', '[entity]') }}
    ),
    
    deleted_object as (
        select *
        from {{ source('[schema]', '[entity]_deleted') }}
    ),
    
    final as (
        select o.*
        from source_object as o
            left join deleted_object as do
                on do.id = do.id
        where do.id is null -- filter out deletes from data
    )
    
    select *
    from final
</pre>
</details>

### Recommendations

<details>
<summary> ✅ Store by source <code>transformation/staging/base/[schema]</code> and name using <code>base_[schema]__[entity]s.sql</code></summary><p></p>

* Base files are very similar to staging files in that we store them by source schema.
* Similar to staging files, we should also include the schema name in the model name. 
  * See [Staging]((../documents/project_and_model_structure.md#staging)) section for more context about benefits to this convention
</details>

<details>
<summary> ✅ Joining in separate delete tables </summary><p></p>

* Sometimes a source system might store deletes in a separate table. Typically we’ll want to make sure we can mark or filter out deleted records for all our models, so we’ll need to join these delete records and filter/label as needed. 
  * We can utilize the base layer to do this join and filtering, to then stage the processed/clean dataset.
</details>

<details>
<summary> ✅ Unioning disparate but symmetrical sources </summary><p></p>

* In some cases, we might have perfectly identical sources, but all loaded into separate schemas in the DB. In this case, it’s easier to maintain staging transformations if all of our sources are unioned together. 
  * In this case, we’d want to handle the unioning in a base model before we carry on with our usual staging model transformations on the (now complete) set — you can dig into more detail on this use case [here](https://discourse.getdbt.com/t/unioning-identically-structured-data-sources/921).
</details>

<details>
<summary> ❌ Joining entities for business analytics </summary><p></p>

* The base layer is not for bringing together different data objects for business analytics. 
  * If we have a use case for bringing together different source objects, this likely qualifies for an intermediate model.
* The base layer is meant to be before the staging layer, and should only be utilized for cleaning and preparing a source dataset.
</details>


# The Rest of The Project

## [Snapshots](https://docs.getdbt.com/docs/build/snapshots)
> Analysts often need to "look back in time" at previous data states in their mutable tables. While some source data systems are built in a way that makes accessing historical data possible, this is not always the case. dbt provides a mechanism, snapshots, which records changes to a mutable table over time.

We use snapshots to record the historical logs of our data sources and transformed models. Sources with slowly-changing dimensions are good candidates for the snapshotting functionality. Snapshots should be treated almost as a data source (as it’s the log of the raw data). Note, you need to utilize the `dbt build` command to snapshot locally.

❗Note that we historically misused dbt Snapshots. In the past, we snapshotted ALL sources and even event stream data. In 2023, we revamped this approach to remove snapshots with no uses and improve snapshots running in excess of 1 minute. **PLEASE be mindful when creating Snapshots**, and 
only build them they're needed for our downstream models.

<details>
<summary>See Snapshot Template</summary><p></p>
<pre>

    {% snapshot [source]__[table_name]_snapshot %}
    
    {{ config(
        tags = [''],
        target_schema = '[source]',
        unique_key = '',
        strategy = '',
        check_cols = '',
      )
    }}
    
    select 
        {{ dbt_utils.star(source('', '')) }}
    from
        {{ source('', '') }}
    
    {% endsnapshot %}
</pre>
</details>

### Recommendations

<details>
<summary> ✅ Store them by schema <code>snapshots/[schema]</code> and name using <code>[schema]__[table]_snapshot</code>. Leave the file name as <code>[table].sql</code></summary><p></p>

* The double underscore is there to disambiguate the name of the table from its source. 
* Use the `deel_` prefix for PostreSQL tables to be future-proof. In addition, for sources that DON’T exist in PostreSQL, we postfix the name with `_deel`. 

* See staging model section for examples.

We, at times, need to snapshot our Snowflake data models for external integrations. The use case for these snapshots is to record a timestamp to leverage an incremental import to the third-party tool. See below for details around naming conventions.
* We organize these snapshots in our Snapshot directory under `Exports`.
  * Within Exports, we utilize a similar naming convention - `export_[source]__[table]_snapshot`.
    * An example case at Deel would be snapshotting the dim_organization table to import only newly changed records.
    * The naming for this snapshot would be, `export_deel_snowflake__dim_organization_snapshot`.

</details>

<details>
<summary> ✅ Use dbt star utility to track all columns </summary><p></p>

* We want to track every new column as soon as they are available, but if there is a set of fields that we want to exclude, with `dbt_utils.star()` we can do it the fastest and easiest.
  * `select *` would work perfectly, but if there is one specific field you want to omit it won’t work anymore.
* Ensures that we are not making any transformations on the raw data (not even aliases, basic calculations).
* Link: https://github.com/dbt-labs/dbt-utils#star-source
</details>

<details>

<summary> ✅ Specify a snapshot strategy </summary><p></p>

A snapshot strategy defines the process to tracking record changes.

* It is a recommended best practice to utilize the `timestamp` strategy
  * The `timestamp` strategy uses an `updated_at` field to determine if a row has changed. If the configured `updated_at` column for a row is more recent than the last time the snapshot ran, then dbt will invalidate the old record and record the new one.
* ✏️ Please note, at Deel we at times do not have a timestamp field that is updated on all DB changes. Any Non ORM DB updates will likely NOT trigger an update on the `updated_at` column for a given table.
  * For this reason, we tend to utilize `strategy = 'check'`.
    * The `check` strategy is useful for tables which do not have a reliable `updated_at` column. This strategy works by comparing a list of columns (or ALL) between their current and historical values. If any of these columns have changed, then dbt will invalidate the old record and record the new one.
      * IF you have a set number of slowly changing dimensions, you can utilize a list of columns for the `check_cols = ['name', 'email']`
      * If you need to run a check across all columns, you can utilize `check_cols = 'all'`
</details>

<details>

<summary> ❌ Don’t use joins within snapshots </summary><p></p>

* Snapshots should be kept separate and have a 1-to-1 relationship with the data sources, as we should treat them sort of as a data source.
* Joins in a snapshot would mean that we are bringing in new data sources or making transformations to the snapshotted data (both might result in data loss).
</details>

## [Seeds](https://docs.getdbt.com/docs/build/seeds)
Seeds are CSV files in the dbt project. They are best suited to static data which doesn't change often.

* Seeds are stored in the `dbt/data` folder. A good practice is to classify seeds in subfolders by business domain. 
* Inside every `dbt/data` subfolder there should be: 
    * A `_seed_descriptions` folder that contains the `.yml` files for every seed within the subfolder.
    * A `_field_descriptions` folder that contains the `.md` files for every seed within the subfolder.
* `.yml` files: 
  * Every seed needs to be declared in a corresponding .yml file, with the same name as the csv filename
  * A description should be added
  * Columns need to be explicitly defined here, and the description should link to the corresponding `.md` file
* `.md` file: just as for the dbt models, the `.md` files contain the descriptions for every column of the seeds
* Tests can be added in `.yml` seed file  :
  * Either to test the whole seed (by calling a test defined in the dbt/tests folder)
  * Or at the column level. **Every time a column is used in a join condition in downstream models, a unique test needs to be declared.**
* By default, column names are not quoted ([quote_columns config](https://docs.getdbt.com/reference/resource-configs/quote_columns#recommended-configuration)). If needed this can be overwritten for a single seed in the `.yml` file
* Explicitly casting column types with the [column_types config](https://docs.getdbt.com/reference/resource-configs/column_types#recommendation) is not mandatory, and is to be used only when the auto-casting made by snowflake is incorrect.
  

### Recommendations

<details>
<summary> ✅ Store seeds in <code>data/</code> and name using <code>[table]s.csv</code>.</summary><p></p>

Consider storing seeds in a sub-directory `data/[domain]/` if there are multiple seeds by area of concern.
</details>

<details>
<summary> ✅ Use seeds for lookup tables. </summary><p></p>

* The most common use case for seeds is loading lookup tables that are helpful for modeling but don’t exist in any source systems. For example, 
  * List of mappings of country codes to country names 
  * List of mappings of UTM parameters to marketing campaigns 
  * List of test IDs to exclude
</details>
<details>
<summary> ❌ Don’t use seeds for loading raw data.</summary><p></p>

* Loading CSVs using seed is not performant for large files. If raw data exists in a system, we should be loading it with a proper EL pipeline. When in doubt, make sure to Slack `@data-platform`.
</details>

## [Macros](https://docs.getdbt.com/docs/build/jinja-macros#macros)
Macros are reusable pieces of SQL or Jinja code that allow you to encapsulate and reuse common logic or transformations across the dbt project. Macros can accept arguments, making them flexible to different contexts. They are particularly useful for handling repetitive tasks, such as custom aggregations, conditional logic, or data type conversions.

<details>
<summary> Example </summary>

Below is an example from the dbt documentation - displaying how a column can be an input to perform some calculation, in this case converting dollars to cents.
```
{% macro convert_cents_to_dollars(column_name, precision=2) %}
  ({{ column_name }} / 100)::numeric(16, {{ precision }})
{% endmacro %}
```
</details>

See dbt documentation for [Jinja](https://docs.getdbt.com/guides/using-jinja?step=1). \
See further documentation for [Jinja](https://jinja.palletsprojects.com/en/3.1.x/templates/).

### Recommendations

<details>
<summary> ✅ Use macros for repeated transformations</code>.</summary><p></p>

* Macros are great for encapsulating repeated logic or complex transformations that you need to apply across multiple models.
</details>

<details>
<summary> ✅ Prefix with verbs on what a macro does and name the file name with the macro name</summary><p></p>

* It is easier to quickly understand what the macro does when using imperative names such as `generate_`, `convert_`, `filter_out_`, etc.
* Name the file with the same macro name e.g. convert_to_full_dayname.sql
</details>

<details>
<summary> ✅ Consider adding inline-comments at the top of a macro</summary><p></p>

* Especially if the macro is complex, consider adding a comment e.g.
    ```sql
    {#-
        Purpose: This macro returns the last or the last non-null value using with an appropriate IGNORE NULLS option.
        By default, it will return the last value regardless of nulls, unless ignore_nulls is set to true.
        
        Usage 1: {{ return_last_value('column_name', 'partition_by_column', 'order_by_column') }}
        Usage 2: {{ return_last_value('column_name', 'partition_by_column1, partition_by_column2', 'order_by_column', true) }}
    -#}
    
    {% macro return_last_value(column_name, partition_by_column, order_by_column, ignore_nulls = false) -%}
        {% if ignore_nulls -%}
        last_value({{ column_name }} ignore nulls) over (partition by {{ partition_by_column }} order by {{ order_by_column }})
        {% else -%}
        last_value({{ column_name }}) over (partition by {{ partition_by_column }} order by {{ order_by_column }})
        {%- endif %}
    {%- endmacro %}
    ```
</details>

<details>
<summary> ✅ Leverage macros from dbt-utils</summary><p></p>

* A number of useful macros are already available in [dbt-utils](https://github.com/dbt-labs/dbt-utils). Important ones to take note of:
  * [group_by](https://github.com/dbt-labs/dbt-utils?tab=readme-ov-file#group_by-source): This macro build a group by statement for fields 1…N
  * [star](https://github.com/dbt-labs/dbt-utils?tab=readme-ov-file#star-source): This macro pulls all the columns from a table excluding the columns listed in the except argument
  * [generate_surrogate_key](https://github.com/dbt-labs/dbt-utils?tab=readme-ov-file#generate_surrogate_key-source)**:** This macro takes a list of field names and returns a hash of the values to generate a unique key

</details>

<details>
<summary> ❌ Don’t overcomplicate macros</summary><p></p>

* Avoid creating overly complex macros that are difficult to understand or maintain. Keep them focused on a specific transformation.
</details>

<details>
<summary> ❌ Don’t hardcode values</summary><p></p>

* Avoid hardcoding values inside your macros whenever possible. Instead, use arguments or variables to make your macros more flexible and reusable.
</details>
