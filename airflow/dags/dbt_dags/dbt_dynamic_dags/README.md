# Dynamic DBT dags

This framework uses a config file to create dbt DAGs that do not have any other operation other than refreshing fivetran if required and running dbt commands. Instead of having individual DAGs for these operations which are hard to maintain, we deleloped this yaml based framework to seamlessly create DAGs.

## Configuration

Below is an example of a configuration

```
- name: jira
  owner: Martin Wanjiru
  schedule_interval: "0 */1 * * *"
  dbt_models_tags: jira
  description: "Extract, load & Transform for jira databases"
  connector_id: catch_magazine
```

| Argument               | Required | Description                                                 | Notes                                                                                                                               |
| ---------------------- | -------- | ----------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `name`               | ✔       | This is the name of the dbt DAG in Airflow                  | To keep all alert dags together and well structured, a `dbt_` prefix is added. This prefix will be added on the name you provide. |
| `owner`              | ✔       | The first and last name of the author of the dbt DAG        | Useful if we need to reach out to you and to identify your dags on Airflow UI.                                                      |
| `schedule_interval`  | ✔       | This is the schedule interval to run the dag in cron syntax | We recommend using `@hourly`, `@daily`, `@weekly`, `@monthly`                                                               |
| `dbt_models_tags`    | ✔       | The tag on the models to be run                             | we support a space separated list of tags in the case of multiple tags                                                              |
| `description`        | ✔       | The description of the DAG                                  |                                                                                                                                     |
| `connector_id`       | X        | The ID of the Fivetran connector to be refreshed            | When this is provided, we will first refresh the connector before running the dbt models.                                           |
| `custom_dbt_command` | X        | A custom dbt command to be executed.                        | When passed the tags parameter is ignored. Make sure you are passing the tags or another model selector on your command.            |
| `start_date`         | X        | Overrides the default start date (2024-01-01)               | Pass a date with the YYYY-MM-DD format.                                                                                             |
| `fivetran_timeout`  | X         | Sets the timeout in minutes for the fivetran sync.          |   Defaults to 60 mins.   
| `fivetran_deferrable` | X        | Sets whether the fivetran sync task is deferrable          | When set to true, the fivetran sync task will be deferrable. Defaults to false. |
| `dataset`            | X        | The Airflow dataset(s) this DAG produces                    | Used to trigger downstream DAGs via Airflow's dataset feature. Accepts a string with the value of a DatasetEnum.                            |
