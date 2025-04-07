import logging
import os
from datetime import datetime, timezone

from airflow.settings import Session
from airflow.models import Variable, TaskInstance
from airflow.plugins_manager import AirflowPlugin
from airflow.exceptions import AirflowException


def setup_sentry():
    try:
        import sentry_sdk
    except ImportError as e:
        raise AirflowException("sentry_sdk is not installed: {}".format(str(e)))

    sentry_dsn = Variable.get("sentry_dsn", None)
    environment = Variable.get("airflow_env", "local")

    sentry_sdk.init(
        dsn=sentry_dsn,
        environment=environment,
        traces_sample_rate=1.0,
        sample_rate=1.0,
        before_send=SentryAirflowEventFormatter(),
        ignore_errors=["DbtExecutionError"],
        max_request_body_size="always",
        max_breadcrumbs=2,
    )


class SentryAirflowEventFormatter:

    def __init__(self):

        self.logger = logging.getLogger("airflow.task")

    def __has_empty_exception(self, sentry_event: dict) -> bool:
        """
        A Python funciton that returns true when a Python event doesn't have
        an exception value.

        Args:
            sentry_event (dict): A dictionary containing Sentry's event.

        Returns:
            bool: Returns true when there is no exception message in the Sentry Event.
        """

        sentry_event.setdefault("exception", {"values": [{"type": "", "value": ""}]})

        return sentry_event["exception"]["values"][0]["value"] == ""

    def __get_airflow_task_instance(self, sentry_event: dict) -> TaskInstance:
        """
        A private function responsible for extracting the dag_id, task_id
        and execution_date from a Sentry event to retrived the corresponding
        Airflow task.

        Args:
            sentry_event (dict): A dictionary containing Sentry's event.

        Return:
            TaskInstance: An Airflow TaskInstance object
        """

        dag_id = sentry_event.get("tags", {}).get("dag_id", None)
        task_id = sentry_event.get("tags", {}).get("task_id", None)
        execution_date = sentry_event.get("tags", {}).get("execution_date", None)

        if not dag_id or not task_id or not execution_date:
            self.logger.warning(
                "It was ot possible to get the Airflow TaskInstance ref for the given sentry event. Skipping."
            )

            return None

        execution_date = datetime.strptime(
            execution_date, "%Y-%m-%dT%H:%M:%S.%fZ"
        ).astimezone(timezone.utc)

        try:
            airflow_db_session = Session()

            airflow_task_instance_query = (
                airflow_db_session.query(TaskInstance)
                .filter(
                    TaskInstance.dag_id == dag_id,
                    TaskInstance.task_id == task_id,
                    TaskInstance.execution_date == execution_date,
                )
                .all()
            )

            if len(airflow_task_instance_query) == 0:
                self.logger.info(
                    "Airflow TaskInstance not found for the given Sentry Event. Skipping."
                )
                return None

            return airflow_task_instance_query[0]
        except Exception as ex:
            self.logger.warning(
                f"It was ot possible to get the Airflow TaskInstance ref for the given sentry event. Details: {ex}."
            )
            return None
        finally:
            self.logger.info("Closing Airflow DB Session.")
            airflow_db_session.close()

    def __set_event_title(self, sentry_event: dict) -> dict:
        """
        A private method responsible for setting the Sentry
        event title.

        Args:
            sentry_event (dict): A dictionary containing Sentry's event.

        Returns:
            dict: A dictionary containing the Sentry's formatted event.
        """

        sentry_event.setdefault("exception", {"values": [{"type": "", "value": ""}]})

        dag_id = sentry_event.get("tags", {}).get("dag_id", None)
        task_id = sentry_event.get("tags", {}).get("task_id", None)

        if not dag_id or not task_id:
            self.logger.warning(
                "It was ot possible to format Sentry Event title due to missing  dag and task ids. Skipping."
            )
            return sentry_event

        sentry_event["exception"]["values"][0][
            "type"
        ] = f":airflow: Failure on Airflow DAG {dag_id}"
        self.logger.warning(f"Setting Sentry Event title. {sentry_event['exception']['values'][0]['type']}")
        return sentry_event

    def __set_event_extras_and_tags(self, sentry_event: dict) -> dict:
        """
        A private method responsible for setting the Sentry
        event tags and additional data.

        Args:
            sentry_event (dict): A dictionary containing Sentry's event.

        Returns:
            dict: A dictionary containing the Sentry's formatted event.
        """

        try:
            sentry_event.setdefault("extra", {})
            sentry_event.setdefault("tags", {})

            airflow_task_instance: TaskInstance = self.__get_airflow_task_instance(
                sentry_event=sentry_event
            )
            airflow_public_url = os.getenv("AIRFLOW_PUBLIC_URL")
            airflow_webserver_base_url = os.getenv("AIRFLOW__WEBSERVER__BASE_URL")
            if airflow_task_instance:
                sentry_event["extra"]["dag_id"] = airflow_task_instance.dag_id
                sentry_event["extra"]["dag_run_id"] = airflow_task_instance.run_id
                sentry_event["extra"]["task_id"] = airflow_task_instance.task_id
                sentry_event["extra"]["log_url"] = (
                    airflow_task_instance.log_url.replace(
                        airflow_webserver_base_url, airflow_public_url
                    )
                )
                sentry_event["tags"]["log_url"] = airflow_task_instance.log_url.replace(
                    airflow_webserver_base_url, airflow_public_url
                )

        except Exception as ex:
            self.logger.warning(
                f"It was not possible to set custom tags and attributes to Sentry event. Details: {ex}."
            )
        finally:
            return sentry_event

    def __call__(self, event, hint):
        self.logger.debug("Formatting Sentry Event before sending it.")

        try:
            if self.__has_empty_exception(sentry_event=event):
                self.logger.warning("There is no error message, discarding Sentry event.")
                return None
            self.logger.info("Customizing Sentry event.")
            event = self.__set_event_extras_and_tags(sentry_event=event)
            event = self.__set_event_title(sentry_event=event)
            return event
        except Exception as ex:
            self.logger.warning(
                f"It was not possible to customize the Sentry event, releasing the RAW event. Details: {ex}"
            )
            return event


class SentryPlugin(AirflowPlugin):
    name = "sentry_plugin"

    def on_load(self, *args, **kwargs):
        setup_sentry()
