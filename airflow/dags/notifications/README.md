
# Slack Notification System

## Intro

We have introduced a YAML based Snowflake >> Slack Notification System that enables the Data Team to create and easily maintain slack alerts for internal department and external business needs. Through a very easy-to-use process, anyone with repo access can create their own alerting messages.

If you have any question about utilizing this feature, please reach out to the `@data-platform` team in Slack.

## Context

### Configuration Notes

Our Slack Notification System is created through a python script. This script relies on a `.yaml` file to identify different argument values. 

| Argument             | Required | Description                                                                                           | Notes                                                                                                                                                                                                                                                |
|----------------------|----------|-------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| `name`               | ✔        | This is the name of the alert and the Airflow DAG to run the alert                                    | To keep all alert dags together and at the bottom of the dags list, all slack alerts dag have the prefix `z_alert_{some_integer}` added to the dag name. This name should be unique in this file. This prefix will be added on the name you provide. |
| `owner`              | ✔        | The first and last name of the author of the alert                                                    | Useful if we need to reach out to you and to identify your dags on Airflow UI.                                                                                                                                                                       |
| `schedule_interval`  |          | This is the schedule interval to run the dag in cron syntax                                           | We recommend using `@hourly`, `@daily`, `@weekly`, `@monthly` or refer to [cron guru](https://crontab.guru/) for a more specific schedule. If you don't provide this parameter you must provide a value for `schedule_datasets`                                                                                                           |
| `schedule_datasets`  |          | This is the [Airflow Dataset](https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html) to be monitored by the dag to add its trigger rule.                                          | When using this parameter, make sure that the dataset was bound by some other DAG within Airflow to ensure that your alert will be triggered properly. If you don't provide this parameter you must provide a value for `schedule_interval`.                                                                                                          |
| `type`               | ✔        | A valid slack alert type.                                                                             | See types below.                                                                                                                                                                                                                                     |
| `channel`           | ✔        | This is the channel ID where you want to send the alert. If you are still testing, use your slack ID. | To get your slack ID, click on your profile in slack and copy Member ID as shown below. Be sure it is an eleven charecter long string starting with U.                                                                                               |
| `message`            | ✔        | The message to be sent to the channel                                                                 | If you need to mention a user in you message, write is as `<@UserID>` where UserID is the user's slack ID (Refer above to see how to get it)                                                                                                         | 
| `model`         | ✔        | The dbt model to be executed. We expect this model to be in `outbound_integration.dbt_slack_alerts` schema. It is best if you make it a view so that the query is run at runtime.        |                                                                                                                                                                                                                                                      |
| `dbt_command`        |          | A dbt command to be run before the alert is executed                                                  |                                                                                                                                                                                                                                                      |
| `slack_users_column` |          | Specify a column name to use for aggregating internal Deel slack_user_id's                            | The aggregated list of users is appended to the bottom of the alert message as a `cc:`                                                                                                                                                               |
| `slack_users_column_type` |          | The type of `slack_users_column`. It is either string or `array`                            | This is useful in the `send_query_results_loop` alert type when you want to tag more than one user. To achieve this, user `array_agg` funtion to aggregate the list of slack user IDs to be tagge. It is best to do a distinct and ordered array aggegate to avoid duplicates                                                                                                                                                            |

<details>
<summary> Ensure that the channel you are sending to has Airflow app integrated. To check, click on channel name, click on integrations tab as shown below. Add Airflow if it is not already added. 
 </summary><p></p>

![Screenshot 2024-02-21 at 17 40 31](https://github.com/letsdeel/data/assets/151854478/2ef3ddb1-96a5-49d8-a812-b491e97ccf86)
</details>

### Formatting Tips

Below you can find some tips for how to format messaging in Slack UI:
* If you want to mention an `@here`, you can utilize `<!here>`
* If you want to mention a Slack Group, you can utilize `<!subteam^ID>`, with ID being the User Group ID
* If you want to hyperlink a file, you can utilize `<https://www.example-link.com|Text for Link>`

### Alert Types

Using the arguments, we dynamically trigger different types of alerts to send to Slack. Currently consists of 3 alert types, with some variety of functionality. 

[//]: # (### send_if_true)
<details>
<summary>1) <code>send_if_true</code> This alert type expects a query that returns a boolean. The alert is triggered if the results are true and does nothing if the query returns false. The alert text is set in the <code>message</code> component of the alert configs. <b>Click</b> for more details about config setup and example output in Slack.
</summary><p></p>

Below is the configuration for an example alert. This is specified in the `slack_alerts_config.yaml`.
<pre>
    - name: test_send_if_true
      owner: Martin Wanjiru 
      type: send_if_true
      schedule_interval: '5 4 * * Mon-Fri'
      channel: C06E8Q1SF1R
      message: |
        OMG! Okay, its happening, everybody stay calm!
        What's the procedure?
        Everybody stay calm!
      model: alert_send_if_true
</pre>

If you want to create a <a href="https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html">dataset aware schedule</a> for your allert you can use the following configuration, just make sure that the dataset is being bound by another task to guarantee that your alert will be triggered correctly.
<pre>
    - name: test_send_if_true
      owner: Martin Wanjiru 
      type: send_if_true
      schedule_datasets:
        - DATASET_NAME
      channel: C06E8Q1SF1R
      message: |
        OMG! Okay, its happening, everybody stay calm!
        What's the procedure?
        Everybody stay calm!
      model: alert_send_if_true
</pre>



This alert has a query specified as <a href="https://github.com/letsdeel/data/blob/master/airflow/dags/notifications/alert_queries/examples/send_if_true.sql">send_if_true</a>. After execution, this alert will send the message output if the query returns the value TRUE. Here is an example of the alert in Slack:

<img width="497" alt="Screenshot 2024-05-09 at 4 34 30 PM" src="https://github.com/letsdeel/data/assets/102390158/5656f696-c71a-426d-b382-23e998cc1ff2">
<br><br>
</details>

[//]: # (### send_query_results)
<details>
<summary>2) <code>send_query_results</code> This alert runs the query specified and sends the results of a query to the given channel in <code>.csv</code> format. It will always send the results when it runs. If the query has no results, the alert won't be sent, but you can be sure that it did run by checking the DAG in airflow. <b>Click</b> for more details about configuration and additional functionality for <b>dynamically tagging Slack Users</b>.
</summary><p></p>

* Below is an example in which we have the confurations set to run the `send_query_results.sql` query and send the results with a message to channel `C06E8Q1SF1R`. 
* One important note, is that we pass an **optional argument** `slack_users_column`, in which we define a column from our query output. 
  * In this example we specify `slack_user_id`, which means that we will aggregate all unique values to a list and format properly to apply Slack tags for each user. This list of users will be appended to the alert message as a `cc: @user1, @user2`.
<pre>
    - name: test_send_query_results
      owner: Martin Wanjiru 
      type: send_query_results
      schedule_interval: '@weekly'
      channel: C06E8Q1SF1R
      message: 'OMG! Okay, its happening, everybody stay calm!'
      model: alert_send_query_results
      slack_users_column: slack_user_id
</pre>
If you want to create a <a href="https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html">dataset aware schedule</a> for your allert you can use the following configuration, just make sure that the dataset is being bound by another task to guarantee that your alert will be triggered correctly.
<pre>
    - name: test_send_query_results
      owner: Martin Wanjiru 
      type: send_query_results
      schedule_datasets:
        - DATASET_NAME
      channel: C06E8Q1SF1R
      message: 'OMG! Okay, its happening, everybody stay calm!'
      model: alert_send_query_results
      slack_users_column: slack_user_id
</pre>
Here is an image of the query in the above example, see that there is a <code>slack_user_id</code> column, as well as a <code>name</code>. 
<img width="577" alt="Screenshot 2024-05-09 at 4 37 51 PM" src="https://github.com/letsdeel/data/assets/102390158/be9b38b1-1225-4969-9cc6-2662c111816f">
<br>
On execution, all the columns except the <code>slack_user_id</code> are sent in the <code>.csv</code> file.
<img width="623" alt="Screenshot 2024-05-09 at 4 38 08 PM" src="https://github.com/letsdeel/data/assets/102390158/edf87fc4-9c27-4a4d-84b1-900da0c5d8c4">
<br><br>
</details>

[//]: # (### send_query_results_loop)
<details>
<summary>3) <code>send_query_results_loop</code> Very similar to <code>send_query_results</code> above, this type expects a <code>slack_users_column</code> and sends separate message for each user. This enables you to start individual slack threads for each user.
</summary><p></p>

* Below is an example in which we have the confurations set to run the `send_query_results.sql` query and send the results with a message to channel `C06E8Q1SF1R`. 
  * In this example an individual message is sent for each user. 
<pre>
    - name: test_send_query_results
      owner: Martin Wanjiru 
      type: send_query_results_loop
      schedule_interval: '@weekly'
      channel: C06E8Q1SF1R
      message: 'OMG! Okay, its happening, everybody stay calm!'
      model: alert_send_query_results
      slack_users_column: slack_user_id
</pre>

If you want to create a <a href="https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html">dataset aware schedule</a> for your allert you can use the following configuration, just make sure that the dataset is being bound by another task to guarantee that your alert will be triggered correctly.

<pre>
    - name: test_send_query_results
      owner: Martin Wanjiru 
      type: send_query_results_loop
      schedule_dataset:
        - DATASET_NAME
      channel: C06E8Q1SF1R
      message: 'OMG! Okay, its happening, everybody stay calm!'
      model: alert_send_query_results
      slack_users_column: slack_user_id
</pre>

Here is an image of the query in the above example, see that there is a <code>slack_user_id</code> column, as well as a <code>name</code>. 
<img width="577" alt="Screenshot 2024-05-09 at 4 37 51 PM" src="https://github.com/letsdeel/data/assets/102390158/be9b38b1-1225-4969-9cc6-2662c111816f">
<br>
On execution, two messages were sent, each tagging the user and attaching the data only relevant to them.
![Screenshot 2024-06-10 at 12 23 33](https://github.com/letsdeel/data/assets/151854478/1e1aa791-0682-40f2-a066-1f7b84a7572a)
<br><br>
</details>

[//]: # (### send_query_results_dm)
<details>
<summary>4) <code>send_query_results_dm</code> This type of alert is exactly the same as <code>send_query_results_loop</code>. The only difference is, instead of sending the messages for each user in slack_user_id column, it sends each slack user a DM with their relevant data. For this reason, in this alert, we set <code>channel: None</code>. See the example below.</summary>
<pre>
    - name: test_send_query_results_dm
      owner: data_platform
      type: send_query_results_dm
      schedule_interval: '@weekly'
      channel: None
      message: This is a test
      model: alert_send_query_results_dm
      slack_users_column: slack_user_id
</pre>

If you want to create a <a href="https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html">dataset aware schedule</a> for your allert you can use the following configuration, just make sure that the dataset is being bound by another task to guarantee that your alert will be triggered correctly.

<pre>
    - name: test_send_query_results_dm
      owner: data_platform
      type: send_query_results_dm
      schedule_dataset:
        - DATASET_NAME
      channel: None
      message: This is a test
      model: alert_send_query_results_dm
      slack_users_column: slack_user_id
</pre>

There is less visibility with this type of alert, so make sure you really need to use it, and check the logs to see what happened when the alert runs.
<br><br>
</details>

[//]: # (### query_output_to_message)
<details>
<summary>5) <code>query_output_to_message</code> This alert type will output a Slack message that contains <b>ONLY</b> the value of a SQL query output. No message is included, however you can dynamically send custom messaging through <code>SELECT</code> statements. <b>Click</b> for details on configuration and example uses in Slack.
The framework expects a query with one column and any number of rows and it will send a message to the slack channel for each row.
</summary><p></p>
In the example below, we have an alert configured to send the output of the query. The message argument is left as an empty string, as the query output will represent the message.
<pre>
    - name: test_query_output_to_message
      owner: Martin Wanjiru 
      type: query_output_to_message
      schedule_interval: '@weekly'
      channel: C06E8Q1SF1R
      message: ''
      model: alert_query_output_to_message
</pre>

If you want to create a <a href="https://airflow.apache.org/docs/apache-airflow/2.7.2/authoring-and-scheduling/datasets.html">dataset aware schedule</a> for your allert you can use the following configuration, just make sure that the dataset is being bound by another task to guarantee that your alert will be triggered correctly.

<pre>
    - name: test_query_output_to_message
      owner: Martin Wanjiru 
      type: query_output_to_message
      schedule_dataset:
        - DATASET_NAME
      channel: C06E8Q1SF1R
      message: ''
      model: alert_query_output_to_message
</pre>

See here for the <a href="https://github.com/letsdeel/data/blob/master/airflow/dags/notifications/alert_queries/examples/query_output_to_message.sql">example query</a>, in which we utilize CTEs to grab dynamic values, and a final <code>SELECT</code> statement to print a string output.
Upon execution, the Slack message keeps the formatting specified in the SQL query. 
<img width="864" alt="Screenshot 2024-05-09 at 4 56 49 PM" src="https://github.com/letsdeel/data/assets/102390158/a47580d6-89ce-41c4-a245-64169608f133">
<hr>
Here is a 🎥 <a href="https://github.com/letsdeel/data/assets/102390158/15bd6540-9ad5-4609-a06a-920ad73d2cff">demo video</a> for how to create a custom text output. See below for the output from the demo.
 <img width="746" alt="Screenshot 2024-05-09 at 4 38 38 PM" src="https://github.com/letsdeel/data/assets/102390158/4adcc13e-acf9-4f98-9b79-1269ec405f91">

<br><br>
</details>

## How to Setup an Alert
To create an alert, update `data/airflow/dags/notifications/slack_alerts_config.yaml` with your alert parameters. You can find details about configurations and alert types above, but here is an example of a slack alert config block.
```
- name: test_alert
  owner: data_platform
  type: send_if_true
  schedule_interval: '@daily' or schedule_datasets: ['DATASET_NAME']
  channel: [your_slack_id]
  message: <@[your_slack_id]> Congrats on sending an alert!
  model: alert_test_model
```
Make sure that
- name is unique. We will check it in CI, but counter check to ensure no other alert has the same name
- The owner name exists [here](https://github.com/letsdeel/data/blob/master/dbt/models/groups.yml)
- the model name exists as model in `outbound_integration.dbt_slack_alerts` schema stored [here](https://github.com/letsdeel/data/tree/master/dbt/models/outbound_integrations/slack_alerts). Ensure you put it in your team's folder and it has DB and schema configured correctly. Ensure you follow the AE standards of creating a model. You can do the model and alert configuration in the same PR.


Once you merge your new alert, go to [airflow UI](https://airflow-webserver.prod.deel/home) and turn on the dag (remember it has a `z_alert` prefix aded to the name you added in the configuration). If you do not have access to airflow UI, follow the instructions [here](https://github.com/letsdeel/data/blob/master/airflow/README.md), but in the meantime, ask reach out to `@data-platform-oncall-engineers` to turn it on for you.
