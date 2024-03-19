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

### Incremental Strategies
<details>
<summary><code>merge</code></summary><p></p>

The merge strategy solves the duplicated records problem. It can handle duplicate records if you specify a unique key (which may be composed of one or more columns). If the unique key already exists in the destination table, merge will update the record, so you will not have duplicates. And if the records don’t exist, merge will insert them.

  * Pros:
    * Can handle duplicates
    * Works well for small tables (less than 1M rows)
    * Can be more efficient than insert+delete when a small portion of the records need to be updated
  * Cons:
    * High processing cost as it has to scan the whole destination table.
    * Requires a unique key to identify duplicates, which may not always be available or easy to define.
</details>

<details>
<summary><code>insert+delete</code></summary><p></p>

The delete+insert strategy is very similar to merge, but instead of updating existing records and inserting new records, it deletes existing records and inserts both new and existing records. As it deletes the existing records in the destination table, you also don’t have duplicates.

* Pros:
  * Can handle duplicates
  * Can be faster than merge for larger tables as it doesn't need to scan the entire table.
  * Can be useful when the majority of the records need to be updated.
* Cons:
  * Higher risk of data loss if the operation fails midway, as it deletes existing records before inserting.
  * Can be slower than merge for smaller tables or when only a small portion of the records need to be updated
</details>

<details>
<summary><code>append</code></summary><p></p>

The append strategy is very straightforward, it just takes the selected records and inserts them into the destination table. It can’t update or delete records, just insert. You can only use this strategy if duplicates aren’t a problem for you.

* Pros:
  * Very simple approach
  * Low computation
* Cons:
  * Does not account for duplicates
</details>


<details>
<summary> What if the columns of my model change? </summary><p></p>

* Unlike with the other models, here we have to configure the behavior of the model in case the schema changes (e.g., a new column is introduced, something is renamed, etc…).
* ✅ We advise to use the `append_new_columns` configuration:
  * Append new columns to the existing table. Note that this setting does not remove columns from the existing table that are not present in the new data.
* ⚠️ Note: None of the `on_schema_change` behaviors backfill values in old records for newly added columns. If you need to populate those values, we recommend running manual updates, or triggering a `--full-refresh`
* Read more about other configurations [here](https://docs.getdbt.com/docs/build/incremental-models#what-if-the-columns-of-my-incremental-model-change).
</details>
