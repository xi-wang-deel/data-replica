from airflow import DAG
from airflow.models import DagRun, Variable
from airflow.utils.state import DagRunState
from airflow.models.taskinstance import TaskInstance
from airflow.providers.slack.operators.slack import SlackAPIPostOperator
from dag_owners.owners import get_owner, get_owner_slack_id
from deel_custom_packages.utils.airflow_utils import log
from deel_custom_packages.utils.aws_utils import Secrets
from deel_custom_packages.utils.dbt_utils import parse_dbt_run_log
from deel_custom_packages.utils.snowflake_utils import (
    write_dbt_build_log_parser_snowflake,
    get_ae_oncall
)
from datetime import timedelta
from typing import Any, Dict, List, Tuple
from textwrap import fill
import os
import uuid
import requests


TEST_SLACK_CHANNEL = "C06E8Q1SF1R"  # test-airflow-alert
DATA_PIPELINE_CHANNEL = "C06BXR86VJ7"  # data-pipeline-error-alerts
DATA_PRODUCTS_CHANNEL = "C095P7QARK4"  # alerts-data-products-prod
AI_PROJECTS_CHANNEL = "C06AAUXM2E5"  # ai-project-alerts


class SlackMessages:
    """
    Class for all the alerts and messages types we send to slack.
    """
    def __init__(self):
        self.default_api_conn = "slack_conn_api"
        self.token = Secrets.get_secret("SLACK_AIRFLOW_TOKEN")
        self.is_prod = Variable.get("is_prod", "false").lower() == "true"
        self.default_channel = "C02CWS21V5G" if self.is_prod else TEST_SLACK_CHANNEL  # airflow -prod

    def __get_log_url(self, context: Dict[str, Any], object_type: str = "dag") -> str:
        """
        Retrieves the log URL for a task instance from the provided context.

        This method constructs the log URL based on the Airflow webserver base URL
        and the environment name. If the `AIRFLOW__WEBSERVER__BASE_URL` environment
        variable is set, it replaces the base URL in the context's log URL with a
        production or staging URL depending on the `AIRFLOW_ENV_NAME` environment
        variable. If the base URL is not set, it defaults to the log URL from the
        context.

        Args:
            context (Dict[str, Any]): The Airflow context dictionary containing
                task instance information.

        Returns:
            str: The constructed log URL for the task instance.
        """
        BASE_URL_ENV_VAR = "AIRFLOW__WEBSERVER__BASE_URL"
        PUBLIC_URL_ENV_VAR = "AIRFLOW_PUBLIC_URL"
        ti = context["task_instance"]
        if object_type == "dag":
            context_log_url = context.get("dag_run").get_task_instance(ti.task_id).log_url
        elif object_type == "task":
            context_log_url = ti.log_url
        else:
            raise ValueError(f"Invalid object type: {object_type}")
        webserver_base_url = os.getenv(BASE_URL_ENV_VAR, "")
        airflow_public_url = os.getenv(PUBLIC_URL_ENV_VAR, "https://airflow-webserver.prod.deel")

        if not webserver_base_url:
            log.info(f"{BASE_URL_ENV_VAR} is not set. Using the context log URL.")
            return context_log_url

        log_url = context_log_url.replace(webserver_base_url, airflow_public_url)

        log.info(f"Constructed log URL: {log_url}")
        return log_url

    def send_message(self, message: str, context:  Dict[str, Any], channel: str = None, kwargs: Dict = {}):
        """
        Sends a slack message to channel. If the channel is not specified, it will send it to the #airflow channel
        """
        channel = channel or self.default_channel
        slack_msg = SlackAPIPostOperator(
            task_id="slack_message_{}".format(uuid.uuid4()),
            dag=context.get("dag"),
            username="airflow",
            text=message,
            channel=channel,
            slack_conn_id=self.default_api_conn,  # this is an airflow connection
            **kwargs,
        )
        slack_msg.execute(context=context)

    def dag_owner_slack_id(self, context: Dict[str, Any]) -> str:
        """
        Gets DAG owner slack ID and formats it
        """
        dag_owner = context.get("dag").owner
        owner_id = get_owner_slack_id(owner_name=dag_owner)
        dag_owner_slack_id = SlackFormatter.format_slack_id(owner_id) if owner_id else ""

        return dag_owner_slack_id

    def send_task_failure_alert(self, context: Dict[str, Any]):
        """
        Function to be used on_failure_callback var on airflow task operators.
        """
        ti = context["task_instance"]
        log_url = self.__get_log_url(context=context)
        msg = (
            f":octagonal_sign: <!here> *{ti.operator} failure!*\n"
            f"The DAG *_{ti.dag_id}_* failed!\n"
            f"Task: *_{ti.task_id}_*\n"
            f"Check the <{log_url}|Log>."
        )
        if "customfivetranoperator" in ti.operator.lower():
            slack_channel = "C06FPFFQKS9"  # data-platform-integrity-checks
            self.send_message(message=msg, context=context, channel=slack_channel)

        else:
            self.send_message(message=msg, context=context)

    def needs_escalation(self, dag_id: str, threshold: int) -> bool:
        """
        Determine if escalate
        """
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

        log.info(
            f"""Checking if the error should be escalated.
            Threshold Hours: {threshold}
            Low Threshold: {low_threshold}
            High Threshold: {high_threshold}
            Last Successful Run: {last_success}
            """
        )

        if low_threshold <= last_success <= high_threshold:
            log.info("******* Sending escalation message *******")
            return True

        return False

    def send_dag_failure_alert(self, context: Dict[str, Any]):
        """
        Sends a failure alert message for a dag. To be used as a DAG `on_failure_callback` method
        """
        dag = context.get("dag")
        dag_id = dag.dag_id
        tags = dag.tags
        tag_data_platform = True if "customer-data-product" in tags else False
        owner_slack_id = self.dag_owner_slack_id(context)
        scalate_config = Variable.get(f"{dag_id}_escalate", {}, deserialize_json=True)
        scalate = self.needs_escalation(dag_id, scalate_config.get("threshold"))
        missing_config = (
            True
            if any({"message", "channel", "threshold"}.difference(scalate_config))
            else False
        )

        if scalate and not missing_config:
            pass
            # self.send_message(
            #     message=scalate_config.get("message"),
            #     context=context,
            #     channel=scalate_config.get("channel"),
            # )

        slack_msg = """
            :warninglight: Hi {owner_slack_id}, the *{dag}* dag failed! {emoji}
            *Task*: {task}
            *Execution Time*: {exec_date}
            :scroll: {log_url}
            """.format(
                task=context.get("task_instance").task_id.split(".")[-1],
                dag=dag_id,
                exec_date="{0:%Y-%m-%d %H:%M:%S}".format(context.get("data_interval_start")),
                log_url=f'<{self.__get_log_url(context=context)}|*Task logs*>',
                emoji=":arrow_up_small:" if scalate_config else "",
                owner_slack_id=owner_slack_id,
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

        if tag_data_platform:
            slack_msg += f"cc {SlackFormatter.format_slack_id('S06H6R3UG7K')}"

        if dag_id.startswith("z_alert_"):
            self.send_message(message=slack_msg, context=context)

        if dag_id.startswith("ds_project_"):
            channel = AI_PROJECTS_CHANNEL if self.is_prod else TEST_SLACK_CHANNEL
            self.send_message(message=slack_msg, context=context, channel=channel)

        if context.get("dag").owner == "Data Fintech IC Forecast Monitoring":
            main_channel = get_owner_slack_id(owner_name="Data Fintech IC Forecast Monitoring", object="channel")
            channel = main_channel if self.is_prod else TEST_SLACK_CHANNEL
            self.send_message(message=slack_msg, context=context, channel=channel)

        if "customer-data-product" in tags:
            channel = DATA_PRODUCTS_CHANNEL if self.is_prod else TEST_SLACK_CHANNEL
            self.send_message(message=slack_msg, context=context, channel=channel)

        if context.get("dag").owner == "DBA":
            main_channel = get_owner_slack_id(owner_name="DBA", object="channel")
            channel = main_channel if self.is_prod else TEST_SLACK_CHANNEL
            self.send_message(message=slack_msg, context=context, channel=channel)

        return

    def send_dag_success_alert(self, context: Dict[str, Any]):
        """
        Sends a success alert message for a dag. To be used as a DAG `on_success_callback` method
        """
        dag = context.get("dag")
        dag_id = dag.dag_id
        owner_slack_id = self.dag_owner_slack_id(context)
        owner_name = context.get("dag").owner
        owner_channel = get_owner_slack_id(owner_name=owner_name, object="channel")
        channel = owner_channel if self.is_prod else TEST_SLACK_CHANNEL

        slack_msg = """
            :white_check_mark: Hi {owner_slack_id}, the *{dag}* dag succeeded!
            *Task*: {task}
            *Execution Time*: {exec_date}
            :scroll: {log_url}
            """.format(
                task=context.get("task_instance").task_id.split(".")[-1],
                dag=dag_id,
                exec_date="{0:%Y-%m-%d %H:%M:%S}".format(context.get("data_interval_start")),
                log_url=f'<{self.__get_log_url(context=context)}|*Task logs*>',
                owner_slack_id=owner_slack_id,
            )

        self.send_message(message=slack_msg, context=context, channel=channel)
        return

    def send_miss_sla(
        self,
        dag: DAG,
        task_list: str,
        blocking_task_list: str,
        slas: List[Tuple],
        blocking_tis: List[TaskInstance],
        context: Dict[str, Any],
    ) -> None:
        """Send SLA missed alert to Slack"""
        owner_slack_id = self.dag_owner_slack_id(context)
        task_instance: TaskInstance = blocking_tis[0]
        blocking_task_list = blocking_task_list.replace("\n", "\n\t\t")
        slack_msg = f"""
            :clock1: Hi {owner_slack_id}, the *{dag.dag_id}* dag missed its SLA!
            *Task*: {task_instance.task_id}
            *Execution Time*: {task_instance.execution_date.strftime("%Y-%m-%d %H:%M:%S")}
            *SLA Time*: {task_instance.task.sla}
            *Task State*: {task_instance.state}
            :scroll: <{task_instance.log_url}|*Task logs*>
        """

        self.send_message(message=slack_msg, context={"dag": dag})
        return

    def send_file(self, file_path: str, message: str = None, channel: str = None) -> Any:
        """
        Send a file to a slack channel
        """
        endpoint = "https://slack.com/api/files.upload"
        channel = channel or self.default_channel
        filename_extension = os.path.basename(file_path)
        filename, extension = os.path.splitext(filename_extension)

        with open(file_path, "r") as f:
            content = f.read()

        header = {
            "Authorization": f"Bearer {self.token}",
            "Content-Type": "application/x-www-form-urlencoded",
        }

        data = {
            "channels": channel,
            "filename": filename_extension,
            "title": filename_extension,
            "initial_comment": message,
            "content": content,
            "filetype": extension,
        }
        log.info(
            f'Sending "{filename_extension}" file to slack channel id {channel}'
        )

        return requests.post(endpoint, headers=header, data=data).json()

    def wrap_pandas_text(self, row):
        """
        wraps pandas dataframe text to 30 chars, so it looks
        good on slack.
        Args:
            row: A pandas dataframe row.
        """
        width = 30
        if row.name == "message":
            width = 70
        return row.map(
            lambda x: fill(str(x), width=width), na_action="ignore"
        )  # str(x) to avoid issues wrapping dtypes != str

    def dbt_error(self, data, context):
        """
        Notifies the appropriate slack channel
        Keyword arguments:
        data: A pandas data frame with the results of DBTLogParser
        context: Airflow context.
        """
        data = data.apply(self.wrap_pandas_text)
        for slack_channel in set(data["slack_id"]):
            filtered_df = data.loc[
                data["slack_id"] == slack_channel,
                ["path", "status", "models_skipped", "depends_on", "message", "model_owner",],
            ]
            for i in range(len(filtered_df)):
                row = filtered_df.iloc[[i]]
                dag_id = context.get("task_instance").dag_id
                log_url = self.__get_log_url(context=context)
                oncall = ", ".join(SlackFormatter.format_slack_id(slack_id) for slack_id in get_ae_oncall())
                owner = row.iloc[0]["model_owner"] or "this team"
                row_without_owner = row.drop(columns="model_owner")
                table = row_without_owner.to_markdown(tablefmt="grid", index=False)
                final_msg = (
                    f"A DBT model/test on `{dag_id}` DAG owned by {owner} experienced a warning or failure. "
                    f"<{log_url}|*Log*>"
                    f"\ncc: {oncall} as oncalls."
                    f"\n{SlackFormatter.format_slack_id('S07LYSCM3PZ')}"  # slack id for Data Platform AE team
                    f"\n\n```\n{table} ```"
                )
                try:
                    self.send_message(
                        message=final_msg,
                        context=context,
                        channel=slack_channel if self.is_prod else TEST_SLACK_CHANNEL
                    )

                except Exception as e:
                    log.error(f"Error sending message to Slack, sending to data-pipeline-error-alerts instead. {e}")
                    warning_msg = (
                        f"This message could not be sent to the configured slack channel {slack_channel}."
                        "\nPlease check that the channel exists\n"
                    )
                    warning_msg += final_msg
                    self.send_message(
                        message=warning_msg,
                        context=context,
                        channel=DATA_PIPELINE_CHANNEL if self.is_prod else TEST_SLACK_CHANNEL
                    )

    def send_dbt_failure_alert(
        self,
        context,
        use_custom_dbt_target_path: bool = False,
        custom_dbt_target_path: str = None
    ):
        """
            Check the dbt target outputs looking for execution failures and warnings

            Args:
                context: Airflow task execution context.
                use_custom_dbt_target_path (bool): A boolean flag, when true, uses the custom dbt target path,
                                                   depending on the value provided at custom_dbt_target_path.
                custom_dbt_target_path (str): A string containing the custom dbt target path, when None if
                                              use_custom_dbt_target_path is true will be replaced by
                                              {os.getenv("DBT_TARGET_PATH")}/{dag_id}.

            Returns:
                None
        """

        ti: TaskInstance = context["task_instance"]

        if use_custom_dbt_target_path and custom_dbt_target_path:
            dbt_target = custom_dbt_target_path
        elif use_custom_dbt_target_path and not custom_dbt_target_path:
            dbt_target = f'{os.getenv("DBT_TARGET_PATH")}/{ti.dag_id}/{ti.task_id}'
        else:
            dbt_target = os.getenv("DBT_TARGET_PATH")

        log_url = context.get("dag_run").get_task_instance(ti.task_id).log_url
        channel = DATA_PIPELINE_CHANNEL if self.is_prod else TEST_SLACK_CHANNEL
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
            log.info("Checking if there are dbt failures and warnings to be sent.")

            data = parse_dbt_run_log(dbt_target)

            if len(data) == 0:
                log.info("There are no dbt failures or warnings, skipping the dbt notification process.")
                return
        except Exception as err:
            log.error(f"Failure while parsing the dbt log. Details: {err}")
            self.send_message(
                message=msg.format(reason="Failure while parsing the dbt log.", err=err),
                context=context,
                channel=channel,
            )
        else:
            try:
                # generate a copy to transform the DF for snowflake purposes without affecting slack.
                data_copy = data.copy()
                write_dbt_build_log_parser_snowflake(data_copy, context)
            except Exception as err:
                log.error(f"Write to Snowflake failed. See {err}")
                data_copy = data_copy.apply(self.wrap_pandas_text)
                self.send_message(
                    message=msg.format(
                        reason="Write to Snowflake failed.",
                        err=data_copy.to_markdown(tablefmt="grid", index=False),
                    ),
                    context=context,
                    channel=channel,
                )
            try:
                self.dbt_error(data, context)
            except Exception as err:
                log.error(f"Send Slack about DBT error failed. See {err}")
                data = data.apply(self.wrap_pandas_text)
                self.send_message(
                    message=msg.format(
                        reason="Send Slack about DBT error failed",
                        err=data.to_markdown(tablefmt="grid", index=False),
                    ),
                    context=context,
                    channel=channel
                )

    def send_ds_dag_failure_alert(self, context: Dict[str, Any]):
        """
        Sends a failure alert message for a dag. To be used as a DAG `on_failure_callback` method
        """
        dag_id = context.get("task_instance").dag_id
        owner_slack_id = self.dag_owner_slack_id(context)

        slack_msg = """
            Hi {owner_slack_id}, the *{dag}* dag failed!
            *Task*: {task}
            *Execution Time*: {exec_date}
            :scroll: {log_url}
            """.format(
                task=context.get("task_instance").task_id.split(".")[-1],
                dag=dag_id,
                exec_date="{0:%Y-%m-%d %H:%M:%S}".format(context.get("data_interval_start")),
                log_url=f'<{self.__get_log_url(context=context)}|*Task logs*>',
                owner_slack_id=owner_slack_id,
            )

        self.send_message(message=slack_msg, context=context, channel="C06E8Q1SF1R")

    def send_gsheet_ingestion_failure_alert(self, context: Dict[str, Any]):
        """
        Sends a failure alert message for a dag. To be used as a DAG `on_failure_callback` method for gsheet ingestion.
        """
        owner_slack_group_name = context.get("owner")
        owner_slack_id = get_owner_slack_id(owner_name=get_owner(owner_name=owner_slack_group_name))
        table_name = context.get("table_name")
        dag_id = context.get("task_instance").dag_id
        task = context.get("task_instance").task_id.split(".")[-1]
        exec_date = "{0:%Y-%m-%d %H:%M:%S}".format(context.get("data_interval_start"))

        slack_msg = (
            f"Hi {SlackFormatter.format_slack_id(slack_id=owner_slack_id)}\n"
            f"The google sheet ingestion for *{table_name}* on the *{dag_id}* dag failed!\n"
            f"*Task*: {task}\n"
            f"*Execution Time*: {exec_date} UTC\n"
            f":scroll: <{self.__get_log_url(context=context, object_type='task')}|*Task logs*>"
        )

        self.send_message(message=slack_msg, context=context)


class SlackFormatter:
    """
    Class for methods that format slack messages
    """
    @staticmethod
    def format_slack_id(slack_id: str) -> str:
        """
        formats a slack user ID for rendering
        """
        if not slack_id:
            return None

        if slack_id.startswith("U"):
            # users
            return f"<@{slack_id}>"

        elif slack_id.startswith("S"):
            # user groups
            return f"<!subteam^{slack_id}>"

        elif slack_id.startswith("C"):
            # channels
            return f"<#{slack_id}>"

        else:
            raise ValueError(f"unknown slack ID {slack_id}")


slack = SlackMessages()


def dag_failure_callback(context):
    slack = SlackMessages()
    slack.send_dag_failure_alert(context)


def task_failure_callback(context):
    slack = SlackMessages()
    slack.send_task_failure_alert(context)


def miss_slas_callback(context):
    slack = SlackMessages()
    slack.send_miss_sla(context)


def dag_success_callback(context):
    slack = SlackMessages()
    slack.send_dag_success_alert(context)
