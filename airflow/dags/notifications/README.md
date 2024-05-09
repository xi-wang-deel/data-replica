# Slack alerts 
This framework enables data folks to create and own slack alerts. It depends on inputs captured in a `.yaml` file. 
Currently, there are two types of slack alerts. 

- `send_query_results` - this runs the query and sends the results of a query to the given channel in `.csv` format. It will always send the results when it runs. if the query has no results, the alert won't be sent, but you can be sure that it did run by checking the DAG in airflow. 
  - Note, we have a functionality to *dynamically tag slack users* in a `cc:` section of the Slack message. You can include a column in the query output for `slack_user_id`, then specify that column naming for the `slack_users_column:` argument in the `slack_alerts_config.yml`. The alert will aggregate all unique values to a list and format properly to apply Slack tags for each user. This list of users will be appended to the alert message as a `cc: @user1, @user2`.
- `send_if_true` - this expects a query that returns a boolean and fires the alert if the results are true and does nothing if the query returns false.
- `query_output_to_message` - this type will output a Slack message that contains ONLY the value of a SQL query output. No message is included, however you can dynamically send custom messaging through SELECT statements.

## alert config
To create an alert, update `data/airflow/dags/notifications/slack_alerts_config.yaml` with your alert parameters. Below is an example of a slack alert parameters.
```
- name: test_1
  owner: Martin
  type: send_query_results
  schedule_interval: '@daily'
  channel: U0665F70PL0
  message: 'OMG! Okay, its happening, everybody stay calm!'
  query_path: alert_queries/test_1.sql
```
name - For each alert, an Airflow dag is created with this name. To keep all alert dags together and at the bottom of the dags list, all slack alerts dag have the prefix `z_alert_{some_integer}` added to the dag name. This name should be unique in this file. This prefix will be added on the name you provide.

owner - your name. Useful if we need to reach out to you and to identify your dags on Airflow UI. 

type - A valid slack alert type. See types above.

schedule_interval - This is the schedule interval to run the dag in cron syntax. We recommend using `@hourly`, `@daily`, `@weekly`, `@monthly` or refer to [cron guru](https://crontab.guru/) for a more specific schedule.

channel - This is the channel ID where you want to send the alert. If you are still testing, use your slack ID. To get your slack ID, click on your profile in slack and copy Member ID as shown below. Be sure it is an eleven charecter long string starting with U. 
![Screenshot 2024-01-30 at 20 10 41](https://github.com/letsdeel/data/assets/151854478/5f8503fa-da29-406a-b847-7f5904e1a26d)

Ensure that the channel you are sending to has Airflow app integrated. To check, click on channel name, click on integrations tab as shown below. Add Airflow if it is not already added. 
![Screenshot 2024-02-21 at 17 40 31](https://github.com/letsdeel/data/assets/151854478/2ef3ddb1-96a5-49d8-a812-b491e97ccf86)


message - The message to be sent to the channel. If you have a long or multiline message, you can write it as
```  
  message: |
    OMG! Okay, its happening, everybody stay calm!
    What's the procedure?
    Everybody stay calm!

```
If you need to mention a user in you message, write is as `<@UserID>` where UserID is the user's slack ID (Refer above to see how to get it)

query_path - the query path of the query to be executed which we expect to be in the alert_queries folder. 

### optional fields
We currently have one optional field in the config

dbt_command - a dbt command to be run before the alert is executed.


Once you merge your diff, go to [airflow UI](https://ff1f63a2-184a-4492-af7d-628733b5b544-vpce.c17.eu-west-1.airflow.amazonaws.com/home) and turn on the dag (You must turn on VPN and log in to AWS to access this). If you do not have access to airflow UI, ask for an account to be created for you in #ask-it channel, but in the meantime, ask reach out to Data Platform team to turn it on for you.
