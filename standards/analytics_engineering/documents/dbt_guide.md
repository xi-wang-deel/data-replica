# dbt Guidelines

We utilize the dbt website to base our standards and structure our dbt project.
* [What is dbt?](https://docs.getdbt.com/docs/introduction)
* [About dbt projects](https://docs.getdbt.com/docs/build/projects)
* [How to structure dbt projects?](https://docs.getdbt.com/best-practices/how-we-structure/1-guide-overview)
* [Materialization best practices](https://docs.getdbt.com/best-practices/materializations/1-guide-overview)

<details>
<summary> 📚 Lessons & Courses </summary>

* https://www.getdbt.com/dbt-learn/lessons/
* https://courses.getdbt.com/collections
</details>

## dbt-docs
dbt has an in-house documentation interface that we utilize to store and interact with our model documentation. Within the platform we can inform the end user of information pertaining to models, individual columns, testing, as well as the raw SQL code. In addition to descriptions and context, the tooling provides model lineage graphs (more details further down this page).

Link: https://dbt-docs.srd.deel.tools/#!/overview

## Lineage Graphs
At a high level, data lineage is a holistic view of a data pipeline — showing how source data can move through different stages of transformation before being surfaced to the end user. We have a tool in dbt-docs that allows us to visualize our project’s model lineage. See below for example lineage view in dbt-docs.

<img width="948" alt="Screenshot 2024-03-18 at 10 24 56 AM" src="https://github.com/letsdeel/data/assets/102390158/ed50b7ed-91da-43fa-8809-f67e5ac327b8">

<details>
<summary> Notes on how to use the interface… </summary>

* In dbt-docs, click on the icon in the bottom right corner to open the lineage graph interface
  * <img width="93" alt="Screenshot 2024-03-18 at 10 27 10 AM" src="https://github.com/letsdeel/data/assets/102390158/b619d34b-73bd-40a5-b504-0e0c1093933c">
* Within the `--select` parameter in the UI, you can specify a `[model_name]`
* Checking for upstream dependencies 
  * Using the `1+[model_name]` - you can visualize all parent nodes that the specified model depends on
  * Increasing the 1 to `2+[model_name]` will return the parent nodes of the output in the previous step
* Checking for downstream dependencies 
  * In order to visualize the downstream models, you will place the +1 after the model name - `[model_name]+1`
* Applying `[model_name]+` will return all downstream models from the one specified
</details>

## Configuring models
The model configuration is a section at the top of dbt models where we can specify model-level configurations. These settings include materialization properties, in our case scheduling tags, and other important functions. It’s a Jinja macro called `config()`.

<details>
<summary> Example </summary>

```
{{
  config(
    materialized = '',
    schema = '',
    tags = [''],
    unique_key = ''
  )
}}
```
</details>

<details>
<summary> Sample Configurations </summary>

* `materialization` - By default, dbt models are materialized as "views". Models can be configured with a different materialization by supplying the `materialized` configuration parameter as shown above.
* `schema` - Users have the ability to set a specific schema where the model is materialized.
  * If a schema is not specified, the schema of the model is the target schema (`dbt`).
  * If a schema is specified, by default, the schema of the model is `dbt_{{ schema }}`.
* `tags` - Tags can be set on models in an effort of resource selection. For instance, we utilize tags as a way to organize our jobs within Airflow. Adding a specific tag will allow Airflow to run it on the correlating job.
* `full_refresh` - If set to `false`, the configured model(s) will not full-refresh when `dbt run --full-refresh` is invoked. It’s good to guard the incremental models that you don’t accidentally want to full-refresh.
* `enabled` - A boolean flag with which you can disable models.
</details>

## dbt Command Line
<details>
<summary>Commands</summary>

* `dbt docs generate` - generate documentation website for a project.
* `dbt docs serve` - This command starts a webserver on port 8000 to serve your documentation locally. The webserver is rooted in your target/ directory. Be sure to run dbt docs generate before dbt docs serve.
* `dbt run` - executes compiled sql model files against the current target database.
* `dbt seed` - loads CSV files into the database
* `dbt snapshot` - executes "snapshot" jobs defined in a project
* `dbt test` - executes tests defined in a project
* `dbt build` - for the selected resources, this command will
  * run models
  * test tests
  * snapshot snapshots
  * seed seeds 
* For the full list of commands and their description, please consult with the [dbt Command reference](https://docs.getdbt.com/reference/dbt-commands) page. Learn more about the [graph operators](https://docs.getdbt.com/reference/node-selection/graph-operators).
</details>

<details>
<summary>Flags</summary>

* `dbt —cache-selected-only run` - you can utilize this command locally to speed up your build time. This is because dbt initiates a full schema scan for every run command, if you don't include the flag. 
  * Specifically, dbt opens a snowflake connection, runs a `show terse objects in schema <schema_name>` command, and then closes snowflake connection for every schema in the db. This is particularly slow for non-EU devs, because of increased latency from query travel time. 
* `--full-refresh` - If you provide the `--full-refresh` flag to `dbt run`, dbt will treat incremental models as table models. 
  * Use this flag when you want to recreate an incremental model (e.g. because of a schema change or just reprocessing the entirety of a model because of a new logic). 
* You can see all the flags that there are [here](https://github.com/dbt-labs/dbt-core/blob/main/core/dbt/flags.py)
</details>

<details>
<summary> Model selection syntax </summary>

* Select models by `dbt [operation] --select` or `dbt [operation] -s` 
  * Example: `dbt run -s model_name` to run the `model_name.sql` model. 
  * An alternative is -m, which is short for `--models`, but `--select` is more general. 
  * By default, `dbt [operation]` will execute on all resources.
* To select multiple models use the following shorthand notations: 
  * `+model_name` selects the model and all upstream models of `model_name` (all ascendants). 
  * `model_name+` selects the model and all downstream models of `model_name` (all descendants). 
  * `model_name+1` selects the model and all direct child models of `model_name`. 
  * `model_name+[n]` selects the model and all downstream models of `model_name` until the nth generation. 
* To read more about the syntax, read the [official docs](https://docs.getdbt.com/reference/node-selection/syntax).
</details>

## Macros
Macros are reusable pieces of logic that we can define in our project and call within different objects. These are similar to functions in that arguments can be inserted to transform a given column, model, etc.

<details>
<summary> Example </summary>

Below is an example from the dbt documentation - displaying how a column can be an input to perform some calculation, in this case converting dollars to cents.
```
{% macro convert_cents_to_dollars(column_name, precision=2) %}
  ({{ column_name }} / 100)::numeric(16, {{ precision }})
{% endmacro %}
```
</details>

## Jinja
See dbt documentation for [Jinja](https://docs.getdbt.com/guides/using-jinja?step=1). \
See further documentation for [Jinja](https://jinja.palletsprojects.com/en/3.1.x/templates/).
