# Dynamic DBT dags 

This framework uses a config file to create dbt DAGs that do not have any other operation other than refreshing fivetran if required and running dbt commands. Instead of having individual DAGs for these operations which are hard to maintain, we deleloped this yaml based framework to seamlessly create and dbt dags. 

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
  | Argument             | Required | Description                                                                                           | Notes                                                                                                                                                                                                                                                |
|----------------------|----------|-------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `name`               | ✔        | This is the name of the dbt DAG in Airflow                                    | To keep all alert dags together and well structured, a `dbt_` prefix is added. This prefix will be added on the name you provide. |
| `owner`              | ✔        | The first and last name of the author of the dbt DAG                                                    | Useful if we need to reach out to you and to identify your dags on Airflow UI.                                                                                                                                                                       |
| `schedule_interval`  | ✔        | This is the schedule interval to run the dag in cron syntax                                           | We recommend using `@hourly`, `@daily`, `@weekly`, `@monthly`
| `dbt_models_tags`  | ✔        | The tag on the models to be run                                           | we support a space separated list of tags in the case of multiple tags
| `description`  | ✔        | The description of the DAG                                           | 
| `connector_id`  | X        | The ID of the Fivetran connector to be refreshed                                           | When this is provided, we will first refresh the connector before running the dbt models.

This configuration needs to be tested on local Airflow before merging code to ensure that it does not break already existing DAGs. For this reason, we have set the DE team as the CODEOWNER. 
