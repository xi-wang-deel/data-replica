from airflow.decorators import dag, task
from airflow.operators.python_operator import BranchPythonOperator
from airflow.utils.dag_parsing_context import get_parsing_context
from dag_owners.owners import get_owner
from datetime import timedelta, datetime
from deel_custom_packages.utils.airflow_utils import log, is_prod
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG
from deel_custom_packages.utils.slack_utils import slack, SlackFormatter, TEST_SLACK_CHANNEL
from deel_custom_packages.utils.snowflake_utils import execute_query
import ast
import os
import subprocess
import yaml


DAG_PREFIX = "z_alert"
WAREHOUSE = os.getenv("SNOWFLAKE_RAW_WAREHOUSE", "AIRFLOW")
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, 'slack_alerts_config.yaml')
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, 'r') as file:
    alert_configs = yaml.safe_load(file)


for alert in alert_configs:
    dag_id = f"{DAG_PREFIX}_{alert['name']}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    default_args = {
        "owner": get_owner(alert["owner"]),
        "depends_on_past": False,
        "start_date": datetime(2024, 1, 1),
        "retries": 1,
        "on_failure_callback": slack.send_dag_failure_alert,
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
            log.info("Checking if to run dbt before executing query")
            print("input to be eveluated if it is a dbt command: ", dbt_command[0])
            check = dbt_command[0] is not None
            if check:
                log.info("dbt command found. Preparing dbt run")
                return 'run_dbt'
            else:
                log.info("No dbt command to run. Skipping dbt")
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
            log.info(f"running the dbt command: {dbt_command} {DBT_CONFIG}")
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
        def run_query(query_path: str):
            """
            Takes in a query path and returns a df of the results
            """
            abs_query_path = os.path.join(current_dir, query_path)
            with open(abs_query_path, 'r') as query:
                query = query.read()
                result = execute_query(query, returns_results=True, warehouse=WAREHOUSE)

                return result

        @task
        def send_slack_alert(
            alert_type: str,
            comment: str,
            channel: str,
            file_name: str,
            tagged_users: str,
            tagged_users_col_type: str = "string",
            **context
        ):
            """
            Sends a slack message
            """
            ti = context["ti"]
            query_results = ti.xcom_pull(task_ids="run_query")

            if alert_type == "send_query_results":
                import pandas as pd
                file_name = f"{file_name}.csv"
                results = pd.DataFrame(query_results)
                if not results.empty:
                    if tagged_users:
                        tagged_users_column = tagged_users.upper()
                        log.info("Preparing to tag users")
                        users = results[tagged_users_column].unique().tolist()
                        results = results.drop(tagged_users_column, axis=1)
                        formatted_users = ", ".join(f"{SlackFormatter.format_slack_id(user)}" for user in users)
                        comment += f"\n cc {formatted_users}"

                    results.to_csv(file_name, index=False)
                    slack.send_file(
                        file_path=file_name, message=comment, channel=channel
                    )
                else:
                    log.info("Query produced no results. Exiting without sending alert.")

            elif alert_type == "send_if_true":
                results = list(query_results[0].values())[0]
                if results is True:
                    print(context.get("dag"))
                    slack.send_message(message=comment, channel=channel, context=context)
                elif results is False:
                    return "Query returned False. Not going to trigger the alert but Dag successful"
                else:
                    raise ValueError(
                        """
                        The query does not return a boolean.
                        This needs to be the case for alert_type = send_if_true.
                        """
                        )
            elif alert_type == "query_output_to_message":
                if query_results:
                    results = [list(d.values())[0] for d in query_results]
                    results = [r for r in results if r is not None]  # remove None values to avoid slack API errors
                    for result in results:
                        slack.send_message(message=result, channel=channel, context=context)
                else:
                    log.info("Query produced no results. Exiting without sending alert.")

            elif alert_type in ("send_query_results_loop", "send_query_results_dm"):
                import pandas as pd
                file_name = f"{file_name}.csv"
                results = pd.DataFrame(query_results)
                if not results.empty:
                    tagged_users_column = tagged_users.upper()
                    users = results[tagged_users_column].dropna().unique().tolist()
                    for user in users:
                        if tagged_users_col_type == "str":
                            message = f"{SlackFormatter.format_slack_id(user)} \n" + comment
                            channel = user if alert_type == "send_query_results_dm" else channel
                        elif tagged_users_col_type == "array":
                            u_lst = ast.literal_eval(user)
                            message = f"{','.join([SlackFormatter.format_slack_id(u) for u in u_lst])} \n" + comment
                            channel = ",".join(u_lst) if alert_type == "send_query_results_dm" else channel

                        user_results = results[results[tagged_users_column] == user]
                        user_results = user_results.drop(tagged_users_column, axis=1)
                        user_results.to_csv(file_name, index=False)
                        slack.send_file(file_path=file_name, message=message, channel=channel)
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
        t_run_query = run_query(alert["query_path"])
        t_send_alert = send_slack_alert(
            alert_type=alert["type"],
            comment=alert["message"],
            channel=alert["channel"] if is_prod() else TEST_SLACK_CHANNEL,
            tagged_users=alert.get("slack_users_column"),
            tagged_users_col_type=alert.get("slack_users_column_type"),
            file_name=alert["name"]
        )
        t_end_task = end_task()

        t_start_task >> branch_task >> [t_run_dbt, t_skip_dbt] >> t_run_query >> t_send_alert >> t_end_task

    slack_alerts_dag()
