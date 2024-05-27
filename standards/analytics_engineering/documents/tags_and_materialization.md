# Tags and Materializations

## Tags
Apply a tag (or list of tags) to a resource. These tags can be used as part of the resource selection syntax. Tags are utilized for refresh rates, and multi model selection for CLI commands.

| Tag         | Description                                                         |
|-------------|---------------------------------------------------------------------|
| hourly      | This tag will refresh the model at an hourly interval.              |                                                                                          
| bi_daily    | This tag will refresh the model twice a day.                        |
| daily       | This tag will refresh the model at a daily interval (UTC midnight). |
| weekly      | This tag will refresh a model once a week.                          |
| monthly     | This tag will refresh a model once a month.                         |

<details>
<summary> See here for a list of Custom tags we utilize </summary><p></p>

| Tag           | Description                                                                                                                                         |
|---------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|
| salesforce    | This custom tag is for the attribution and salesforce models. The refresh rate is every 12 hours to minimize the number of API calls to salesforce. |                                                                                          
| gainsight     | This custom tag is for the Gainsight inbound tables. The refresh rate is every hour.                                                                |
</details>

## [Materialization](https://docs.getdbt.com/docs/build/materializations#materializations)

There are different ways to store the data in our database. It is important to consider the functionality of a model when deciding the type of materialization. As a best practice, we should have staging files set up with the view materialization. After the staging layer, we should utilize table materializations unless performance becomes an issue, in which we can mature to incremental strategies.

See below for more details about each and links to helpful materials on the dbt site.

<details>
<summary>When using the <code>view</code> materialization, your model is rebuilt as a view on each run, via a <code>create view as</code> statement. </summary><p></p>

* Pros: No additional data is stored, views on top of source data will always have the latest records in them.
* Cons: Views that perform significant transformation, or are stacked on top of other views, are slow to query. 
* Advice: Views are best suited for models that do not do significant transformation, e.g. renaming, recasting columns. (For example, staging files.)
</details>

<details>
<summary>When using the <code>table</code> materialization, your model is rebuilt as a table on each run, via a <code>create table as</code> statement. </summary><p></p>

* Pros: Tables are fast to query
* Cons:
  * Tables can take a long time to rebuild, especially for complex transformations 
  * New records in underlying source data are not automatically added to the table 
* Advice:
  * Use the table materialization for any models being queried by BI tools, to give your end user a faster experience. (For example, models in marts.)
  * Also use the table materialization for any slower transformations that are used by many downstream models. (For example, fact/dim and intermediate models.)
</details>

<details>
<summary><code>Incremental</code> models allow dbt to insert or update records into a table since the last time that dbt was run. </summary><p></p>

* Pros: You can significantly reduce the build time by just transforming new records
* Cons: Incremental models require extra configuration and are an advanced usage of dbt. Read more about using incremental models [here](https://docs.getdbt.com/docs/build/incremental-models).
* Advice:
  * Incremental models are best for event-style data
  * Use incremental models when your `dbt run`'s are becoming too slow (i.e. don't start with incremental models)
  * Make sure to read up about different [incremental strategies](https://docs.getdbt.com/docs/build/incremental-models#about-incremental_strategy) to ensure you utilize the best fit.
</details>

### Incremental Modeling
Incremental modeling can be extremely helpful as our data objects grow in size, as well as performing complex transformations that are computationally heavy.

We need 3 key things in order to accomplish the above:
1. A configuration that tells dbt we want to build incrementally and the unique identifier for modifications/updates
2. A conditional block that wraps a filter and only applies it when we want it
3. A filter to select just the new or updated records

See [dbt example](https://docs.getdbt.com/best-practices/materializations/4-incremental-models#incremental-conditions) for an incremental model. This example utilizes a `merge` strategy by default as a unique_id is present, signaling to dbt a record may need to be updated. See section below for more details about **incremental strategies**.

```
    {{
        config(
            materialized='incremental',
            unique_key='order_id'
        )
    }}
    
    select * 
    from orders
    
    {% if is_incremental() %} 
    -- this condition will execute when the materialization is set to incremental
    
      where updated_at > (select coalesce(max(event_time), '1900-01-01') from {{ this }}) 
      -- utilize the {{ this }} parameter to reference the current table
    
    {% endif %}
```

**🕒 Considerations for Late Arriving Data**
* In some cases, we will have data objects that update within an understood timeframe. For example, you may have an invoice that is issued on a given day. Over the next 2 weeks, you expect updated values to appear on the invoice object. 
  * We can adjust the filter to account for this window of time as such, `where updated_at > (select max(updated_at) - interval '2 weeks' from {{ this }})`.
* In other cases, we may have extremely late data, or data fixes to historical records. We will not always be able to handle large windows of time in the `WHERE` clause.
  * We have options for handling these cases:
    * If we have an adhoc data fix applied, we can utilize the `adhoc` DAG to run our model with the `--full-refresh` command. See [here](https://wiki.deel.network/i/5987) for more details about this functionality.
      * If your model CANNOT be full refreshed, then you can reach out to the Data Engineering team for assistance in back-filling historical records.
    * If we have a data model with a high volume of historical data changes, we can implement a **scheduled full refresh** on a separate DAG. An example would be an incremental model running daily, however we run the model on a DAG with a `--full-refresh` on Sundays.


### Incremental Strategies
#### merge
<details>
<summary>The <code>merge</code> strategy solves the duplicated records problem. It can handle duplicate records if you specify a unique key (which may be composed of one or more columns). If the unique key already exists in the destination table, merge will update the record, so you will not have duplicates. And if the records don’t exist, merge will insert them.</summary><p></p>

  * Pros:
    * Can handle duplicates
    * Works well for small tables (less than 1M rows)
    * Can be more efficient than insert+delete when a small portion of the records need to be updated
  * Cons:
    * High processing cost as it has to scan the whole destination table.
    * Requires a unique key to identify duplicates, which may not always be available or easy to define.
</details>

#### delete+insert
<details>
<summary>The <code>delete+insert</code> strategy is very similar to merge, but instead of updating existing records and inserting new records, it deletes existing records and inserts both new and existing records. As it deletes the existing records in the destination table, you also don’t have duplicates.</summary><p></p>

* Pros:
  * Can handle duplicates
  * Can be faster than merge for larger tables as it doesn't need to scan the entire table.
  * Can be useful when the majority of the records need to be updated.
* Cons:
  * Higher risk of data loss if the operation fails midway, as it deletes existing records before inserting.
  * Can be slower than merge for smaller tables or when only a small portion of the records need to be updated
</details>

#### append
<details>
<summary>The <code>append</code> strategy is very straightforward, it just takes the selected records and inserts them into the destination table. It can’t update or delete records, just insert. You can only use this strategy if duplicates aren’t a problem for you.
<br>
<br>
📝 Toggle for <code>append</code> implementation details.</summary><p></p>

* Pros:
  * Very simple approach
  * Low computation
* Cons:
  * Does not account for duplicates
    
**How can you implement an `append` strategy?**
* In order to apply the `append` starategy, you simply **EXCLUDE** a `unique_key` configuration in dbt.
* Often, you'll want to filter for "new" rows, as in, rows that have been created since the last time dbt ran this model. 
  * The best way to find the timestamp of the most recent run of this model is by checking the most recent timestamp in your target table. dbt makes it easy to query your target table by using the "{{ this }}" variable.


(_example from [dbt documentation](https://docs.getdbt.com/docs/build/incremental-models#filtering-rows-on-an-incremental-run))_
<pre>

{{
    config(
        materialized='incremental'
    )
}}

select
    *
from {{ ref('app_data_events') }}

{% if is_incremental() %}

  -- this filter will only be applied on an incremental run
  -- (uses >= to include records whose timestamp occurred since the last run of this model)
  where event_time >= (select coalesce(max(event_time), '1900-01-01') from {{ this }})

{% endif %}

</pre> 

**Additional Uses**

At Deel, we also use `append` incremental models to mimic the behavior of a snapshot. This can be very helpful as the computation is usually much lighter for the `append` model. We accomplish this through an execution of a query with an `inserted_at` timestamp. (_see below for example_)

<pre>

{{
  config(
    materialized = 'incremental',
    on_schema_change='append_new_columns',
    schema = 'gainsight_deel',
    tags = ['daily'],
    full_refresh = false
  )
}}

-- This table is for building a daily perspective into Gainsight Company API data over time
-- We append each day so that we can track things like churn reasons historically

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['organization_id_2_gc', 'current_date()']) }} as unique_key,
        current_date() as inserted_at,
        *
    from {{ source('gainsight_customer_success', 'company') }}
)

select *
from final
{% if is_incremental() %}
  -- add this condition to avoid duplicates on consecutive runs for the daily DAG
  where inserted_at > (select max(inserted_at) from {{ this }}) 
{% endif %}

</pre>    
</details>

### What if the columns of my model change?

* Unlike with the other models, here we have to configure the behavior of the model in case the schema changes (e.g., a new column is introduced, something is renamed, etc…).
  * `ignore`: dbt default behavior
  * `fail`: Triggers an error message when the source and target schemas diverge
  * `append_new_columns`: Append new columns to the existing table. Note that this setting does not remove columns from the existing table that are not present in the new data.
  * `sync_all_columns`: Adds any new columns to the existing table, and removes any columns that are now missing. Note that this is inclusive of data type changes.

⚠️ Note: None of the `on_schema_change` behaviors backfill values in old records for newly added columns. If you need to populate those values, we recommend running manual updates, or triggering a `--full-refresh`

Read more about configurations [here](https://docs.getdbt.com/docs/build/incremental-models#what-if-the-columns-of-my-incremental-model-change).
