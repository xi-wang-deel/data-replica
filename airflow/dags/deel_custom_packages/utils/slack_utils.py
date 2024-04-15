import os
import uuid
import requests
import logging
from textwrap import fill
from datetime import timedelta
from typing import Any, Dict, List, Tuple

from airflow import DAG
from airflow.models import DagRun, Variable
from airflow.utils.state import DagRunState

# TODO: After AF migration, change the below to: from airflow.hooks.base import BaseHook
from airflow.hooks.base_hook import BaseHook
from airflow.models.taskinstance import TaskInstance
from airflow.providers.slack.operators.slack_webhook import SlackWebhookOperator
from airflow.providers.slack.operators.slack import SlackAPIPostOperator
from deel_custom_packages.utils.aws_utils import aws_secret
from deel_custom_packages.utils.dbt_utils import parse_dbt_run_log
from deel_custom_packages.utils.snowflake_utils import (
    write_dbt_build_log_parser_snowflake,
)

DEFAULT_WEBHOOK_CONN = "slack_conn"
DEFAULT_API_CONN = "slack_conn_api"
AIRFLOW_VERSION = Variable.get("airflow_version", "2.6.3")


def send_slack(
    message: str,
    context: Dict[str, Any],
    connection: str = DEFAULT_WEBHOOK_CONN,
    kwargs: dict = None,
):
    kwargs = {} if kwargs is None else kwargs
    if AIRFLOW_VERSION == "2.6.3":
        connection_dict = {
            "http_conn_id": connection,
            "webhook_token": BaseHook.get_connection(connection).password,
        }
    elif AIRFLOW_VERSION == "2.8.1":
        connection_dict = {
            "slack_webhook_conn_id": connection,
        }
    kwargs.update(connection_dict)

    slack_alert = SlackWebhookOperator(
        task_id="slack_message_{}".format(uuid.uuid4()),
        dag=context.get("dag"),
        message=message,
        username="airflow",
        **kwargs,
    )
    slack_alert.execute(context=context)

    return


def send_slack_message_api(message: str, context: Dict[str, Any], channel: str):
    """sends a slack message to a channel using the slack API (not webhook)"""
    api_token = aws_secret("SLACK_AIRFLOW_TOKEN")
    if AIRFLOW_VERSION == "2.6.3":
        connection_dict = {
            "token": api_token,
        }
    elif AIRFLOW_VERSION == "2.8.1":
        connection_dict = {
            "slack_conn_id": DEFAULT_API_CONN,
        }
    slack_msg = SlackAPIPostOperator(
        task_id="slack_message_{}".format(uuid.uuid4()),
        dag=context.get("dag"),
        username="airflow",
        text=message,
        channel=channel,
        **connection_dict,
    )
    slack_msg.execute(context=context)


def send_task_failure_alert(context):
    """Function to be used on_failure_callback var on airflow task operators."""
    ti = context["task_instance"]
    log_url = context.get("dag_run").get_task_instance(ti.task_id).log_url
    msg = (
        f":octagonal_sign: <!here> *{ti.operator} failure!*\n"
        f"The DAG *_{ti.dag_id}_* failed!\n"
        f"Task: *_{ti.task_id}_*\n"
        f"Check the <{log_url}|Log>."
    )
    # This was initially implemented to catch fivetran connector issues and send it to the #data_infra_team channel
    # For future uses we can implement a more sphisticated system (using AF vars).
    if "fivetranoperator" in ti.operator.lower():
        slack_channel = "C04J5S4U6Q7"  # data_infra_team channel
        send_slack_message_api(msg, context, slack_channel)


def slack_alert(context: Dict[str, Any]):
    dag_id = context.get("task_instance").dag_id
    scalate_config = Variable.get(f"{dag_id}_escalate", {}, deserialize_json=True)
    scalate = needs_escalation(dag_id, scalate_config.get("threshold"))
    missing_config = (
        True
        if any({"message", "channel", "threshold"}.difference(scalate_config))
        else False
    )

    if scalate and not missing_config:
        send_slack(
            message=scalate_config.get("message"),
            context=context,
            connection=scalate_config.get("channel"),
        )

    slack_msg = """
        :poop: The *{dag}* dag failed! {emoji}
        *Task*: {task}
        *Execution Time*: {exec_date}
        :scroll: {log_url}
    """.format(
        task=context.get("task_instance").task_id.split(".")[-1],
        dag=dag_id,
        exec_date="{0:%Y-%m-%d %H:%M:%S}".format(context.get("data_interval_start")),
        log_url=f'<{context.get("task_instance").log_url}|*Task logs*>',
        emoji=":arrow_up_small:" if scalate_config else "",
    )

    if scalate_config and missing_config:
        slack_msg += f"\n\n:alert: *Fix the escalation Airflow variable for {dag_id}!*"
        slack_msg += (
            f"\nThe variable must be _{dag_id}_escalate_"
            + ' = `{"threshold": hours, "message": "str", "channel": "str"}`'
        )
        slack_msg += (
            "\nPs. The Airflow Slack app needs permission to write to a channel. "
            "Also, the channel var must be an Airflow connection!"
        )

    send_slack(message=slack_msg, context=context)
    return


def needs_escalation(dag_id: str, threshold: int) -> bool:
    """Determine if escalate"""
    if threshold is None:
        return False

    failed_runs = DagRun.find(dag_id=dag_id, state=DagRunState.FAILED)
    success_runs = DagRun.find(dag_id=dag_id, state=DagRunState.SUCCESS)

    if not failed_runs or not success_runs:
        return False

    failed_runs.sort(key=lambda x: x.execution_date, reverse=True)
    success_runs.sort(key=lambda x: x.execution_date, reverse=True)

    last_fail = failed_runs[0].execution_date
    last_success = success_runs[0].execution_date

    # Check for number of runs. The issue here is avoiding spaming the channel
    # if last_success < failed_runs.get(threshold -1).execution_date): return True

    # Check time range
    high_threshold = last_fail - timedelta(hours=threshold - 0.20)
    low_threshold = last_fail - timedelta(hours=threshold + 0.20)

    logging.info(
        f"""Checking if the error should be escalated.
        Threshold Hours: {threshold}
        Low Threshold: {low_threshold}
        High Threshold: {high_threshold}
        Last Successful Run: {last_success}
        """
    )

    if low_threshold <= last_success <= high_threshold:
        logging.info("******* Sending escalation message *******")
        return True

    return False


def slack_miss_sla(
    dag: DAG,
    task_list: str,
    blocking_task_list: str,
    slas: List[Tuple],
    blocking_tis: List[TaskInstance],
) -> None:
    """Send SLA missed alert to Slack"""

    task_instance: TaskInstance = blocking_tis[0]
    blocking_task_list = blocking_task_list.replace("\n", "\n\t\t")
    slack_msg = f"""
        :clock1: The *{dag.dag_id}* dag missed its SLA!
        *Task*: {task_instance.task_id}
        *Execution Time*: {task_instance.execution_date.strftime("%Y-%m-%d %H:%M:%S")}
        *SLA Time*: {task_instance.task.sla}
        *Task State*: {task_instance.state}
        :scroll: <{task_instance.log_url}|*Task logs*>
    """

    send_slack(slack_msg, {"dag": dag})
    return


def send_slack_file(
    file_path: str, comment: str = None, connections: str = "slack_conn"
) -> Any:
    """
    Send a file to a slack channel

    connections: It can be a list of channels of channel IDs or keys in Airflow variable ``slack_channels``.
    """
    channels_input = connections.split()
    channel_ids = []
    channel_names = []
    for input in channels_input:
        if len(input) == 11 and input.isupper():
            channel_ids.append(input)
        else:
            channel_names.append(input)

    slack_channels: dict = Variable.get("slack_channels", {}, deserialize_json=True)
    channels_ids_parsed = [v for k, v in slack_channels.items() if k in channel_names]
    channel_ids_list = channels_ids_parsed + channel_ids
    channels = " ".join(channel_ids_list)

    if not channels.strip():
        raise ValueError(
            f"Failed to send file over Slack. The connection/s {connections} "
            f'were not found in the Airflow variable "slack_channels"'
        )

    token = aws_secret("SLACK_AIRFLOW_TOKEN")
    endpoint = "https://slack.com/api/files.upload"

    filename_extension = os.path.basename(file_path)
    filename, extension = os.path.splitext(filename_extension)

    with open(file_path, "r") as f:
        content = f.read()

    header = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/x-www-form-urlencoded",
    }

    data = {
        "channels": channels,
        "filename": filename_extension,
        "title": filename_extension,
        "initial_comment": comment,
        "content": content,
        "filetype": extension,
    }
    logging.info(
        f'Sending "{filename_extension}" file to slack channel id/s {channels}'
    )

    return requests.post(endpoint, headers=header, data=data).json()


def wrap_pandas_text(row):
    """This function wraps pandas dataframe text to 30 chars, so it looks
    good on slack.
    Args:
        row: A pandas dataframe row.
    """
    width = 30
    if row.name == "message":
        width = 50
    return row.map(
        lambda x: fill(str(x), width=width), na_action="ignore"
    )  # str(x) to avoid issues wrapping dtypes != str


def slack_dbt_error(data, context):
    """
    Notifies the appropriate slack channel
    Keyword arguments:
    data: A pandas data frame with the results of DBTLogParser
    context: Airflow context.
    """
    msg = """<!here> A DBT model or test owned by this team has experienced a warning or failure. <{url}|*Log*>
        ```\n{table} ```
        """
    data = data.apply(wrap_pandas_text)
    for slack_channel in set(data["slack_id"]):
        filtered_df = data.loc[
            data["slack_id"] == slack_channel,
            ["model_owner", "path", "status", "depends_on", "message"],
        ]
        table = filtered_df.to_markdown(tablefmt="grid", index=False)
        final_msg = msg.format(table=table, url=context.get("task_instance").log_url)
        send_slack_message_api(
            message=final_msg,
            context=context,
            channel=slack_channel,
        )


def send_dbt_failure_alert(context):
    """function to be used with the param on_call_failure on the dbt build tasks"""
    # TODO: Once we have the DBT_TARGET_PATH set, we must take the value from there.

    dbt_target = "/tmp/dbt_target"
    ti = context["task_instance"]
    log_url = context.get("dag_run").get_task_instance(ti.task_id).log_url
    slack_channel = "C06BXR86VJ7"  # data-pipeline-error-alerts
    msg = (
        f"The DAG *_{ti.dag_id}_* failed!\n"
        f"Task: *_{ti.task_id}_*\n"
        f"Check the <{log_url}|Log>.\n"
        f"*{{reason}}*\n"
        "```\n"
        f"{{err}}\n"
        "```\n"
    )

    try:
        data = parse_dbt_run_log(dbt_target)

    except Exception as err:
        send_slack_message_api(
            msg.format(reason="Failure while parsing the dbt log.", err=err),
            context,
            slack_channel,
        )
    else:
        try:
            # generate a copy to transform the DF for snowflake purposes without affecting slack.
            data_copy = data.copy()
            write_dbt_build_log_parser_snowflake(data_copy, context)
        except Exception as err:
            logging.error(f"Write to Snowflake failed. See {err}")
            data_copy = data_copy.apply(wrap_pandas_text)
            send_slack_message_api(
                msg.format(
                    reason="Write to Snowflake failed.",
                    err=data_copy.to_markdown(tablefmt="grid", index=False),
                ),
                context,
                slack_channel,
            )
        try:
            slack_dbt_error(data, context)
        except Exception as err:
            logging.error(f"Send Slack about DBT error failed. See {err}")
            data = data.apply(wrap_pandas_text)
            send_slack_message_api(
                msg.format(
                    reason="Send Slack about DBT error failed",
                    err=data.to_markdown(tablefmt="grid", index=False),
                ),
                context,
                slack_channel,
            )
