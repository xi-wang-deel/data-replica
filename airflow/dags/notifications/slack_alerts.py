from airflow.decorators import dag, task
from airflow.operators.python_operator import BranchPythonOperator
from airflow.utils.dag_parsing_context import get_parsing_context
from airflow.utils.dates import days_ago
from datetime import timedelta
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack_file, send_slack_message_api
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
import logging
import os
import subprocess
import yaml


DAG_PREFIX = "z_alert"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, 'slack_alerts_config.yaml')
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, 'r') as file:
    alert_configs = yaml.safe_load(file)

for idx, alert in enumerate(alert_configs):
    # using idx to enforce uniqueness if users create dags with the same name
    dag_id = f"{DAG_PREFIX}_{idx}_{alert['name']}"
    if current_dag_id is not None and current_dag_id != dag_id:
        continue
    default_args = {
        "owner": alert["owner"],
        "depends_on_past": False,
        "start_date": days_ago(1),
        "retries": 1,
        "on_failure_callback": slack_alert,
        "retry_delay": timedelta(minutes=1),
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=alert["schedule_interval"],
        max_active_runs=1,
        catchup=False,
        tags=["slack_alert", "dynamic"],
        default_args=default_args,
        )
    def slack_alerts_dag():
        @task
        def start_task():
            """
            Dummy task to mark the beginning of the dag
            """
            print("starting task")

        def dbt_command_check(*dbt_command):
            """
            Decides whether to run a dbt command
            """
            logging.info("Checking if to run dbt before executing query")
            print("input to be eveluated if it is a dbt command: ", dbt_command[0])
            check = dbt_command[0] is not None
            if check:
                logging.info("dbt command found. Preparing dbt run")
                return 'run_dbt'
            else:
                logging.info("No dbt command to run. Skipping dbt")
                return 'skip_dbt'

        branch_task = BranchPythonOperator(
            task_id='checking_dbt_commands',
            python_callable=dbt_command_check,
            op_args=[alert.get("dbt_command")],
        )

        @task
        def run_dbt(dbt_command: str):
            """
            Executed a dbt command
            """
            logging.info(f"running the dbt command: {dbt_command} {DBT_CONFIG}")
            result = subprocess.run(
                f"{dbt_command} {DBT_CONFIG}",
                shell=True,
                check=True,
                text=True,
                capture_output=True
            )
            return result.stdout.strip()

        @task
        def skip_dbt():
            """
            Dummy task skip dbt run
            """
            print("Skipping dbt run sice no dbt command provided")

        @task(trigger_rule="one_success")
        def execute_query(query_path: str):
            """
            Takes in a query path and returns a df of the results
            """
            abs_query_path = os.path.join(current_dir, query_path)
            with open(abs_query_path, 'r') as query:
                query = query.read()
            try:
                conn = snowflake_connection()
                cursor = conn.cursor()
                logging.info(f"executing the query below\n {query}")
                result = cursor.execute(query).fetch_pandas_all()
                logging.info("query executed")
                return result

            except Exception as error:
                print('There was an error connecting to Snowflake: ', error)

            finally:
                cursor.close()
                conn.close()

        if alert["type"] == "send_query_results":
            @task
            def send_slack_alert(comment, channel, file_name, **context):
                """
                Sends a slack mnessage with an attached file
                """
                ti = context["ti"]
                file_name = f"{file_name}.csv"
                results = ti.xcom_pull(task_ids="execute_query")
                if not results.empty:
                    results.to_csv(file_name, index=False)
                    send_slack_file(
                        file_path=file_name, comment=comment, connections=channel
                    )
                else:
                    logging.info("Query produced no results. Exiting without sending alert.")
        elif alert["type"] == "send_if_true":
            @task
            def send_slack_alert(comment, channel, file_name, **context):
                """
                Sends a slack message with an attached file
                """
                ti = context["ti"]
                results = ti.xcom_pull(task_ids="execute_query")
                results = results.values.tolist()
                if results[0][0] is True:
                    print(context.get("dag"))
                    send_slack_message_api(message=comment, channel=channel, context=context)
                elif results[0][0] is False:
                    return "Query returned False. Not going to trigger the alert but Dag successful"
                else:
                    raise ValueError(
                        """
                        The query does not return a boolean.
                        This needs to be the case for alert_type = send_if_true.
                        """
                        )

        else:
            raise ValueError("Slack alert type unknown")

        @task
        def end_task():
            """
            Dummy task to mark the end of the dag
            """
            print("ending task")

        t_start_task = start_task()
        t_run_dbt = run_dbt(alert.get("dbt_command"))
        t_skip_dbt = skip_dbt()
        t_execute_query = execute_query(alert["query_path"])
        t_send_alert = send_slack_alert(
            comment=alert["message"],
            channel=alert["channel"],
            file_name=alert["name"]
        )
        t_end_task = end_task()

        t_start_task >> branch_task >> [t_run_dbt, t_skip_dbt] >> t_execute_query >> t_send_alert >> t_end_task

    slack_alerts_dag()
