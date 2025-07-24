# TODO: uncomment this to test the workaround. REMOVE FOR PROD
# from airflow.models.variable import Variable
from airflow.exceptions import AirflowException
from airflow.utils.decorators import apply_defaults
from deel_custom_packages.utils.aws_utils import Secrets
from fivetran_provider_async.operators import FivetranOperator
import logging
import time
import requests


log = logging.getLogger("airflow.task")


class CustomFivetranOperator(FivetranOperator):
    @apply_defaults
    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self.base_url = "https://api.fivetran.com/v1/connectors"
        self.auth = (Secrets.get_secret("FIVETRAN_API_KEY"), Secrets.get_secret("FIVETRAN_API_SECRET"))
        self.headers = {
            "Content-Type": "application/json",
        }
        self.session = ""

    def leo_workaround(self):
        """workaround for connector not sending a response once the sync is started. It seems that after triggering the
        sync, the connector is not sending a response until the sync is completed.
        This is a workaround to check the connector status every 10 seconds until the sync is completed.
        """
        log.info("WORKAROUND!! KEEP AN EYE ON https://status.fivetran.com/ FOR UPDATES ON THE API ISSUE. ")

        # trigger the sync
        hook = self.hook
        hook.prep_connector(self._connector_id, self.schedule_type)
        last_sync = hook.start_fivetran_sync(self._connector_id)

        log.info(f"Last sync: {last_sync}")
        time.sleep(30)

        # check the sync status
        sync_status = self.check_sync_status()
        log.info(f"Sync status: {sync_status}")

        # wait for the sync to complete
        while self.check_sync_status() == "syncing":
            log.info("Sync is still running. Waiting for 20 seconds...")
            time.sleep(20)

        log.info("Sync completed")

    def execute(self, context, retries=1, max_retries=3):

        # TODO: remove this to test the workaround. REMOVE FOR PROD
        # airflow_env = str(Variable.get("airflow_env", "local")).lower()
        # if airflow_env != "prod":
        #     log.info(f"Running on '{airflow_env}' environment. Skipping Fivetran sync.")
        #     return None
        connector_status = self.check_connector_status()

        if connector_status == "connected":
            log.info(f"{self.connector_id} connector is connected. Proceeding to refresh.")
            # super().execute(context)
            self.leo_workaround()
        else:
            if retries <= max_retries:
                log.info(f"Connector is not connected. Attempt {retries} of {max_retries}")
                log.info("Testing connector and waiting for 3 minutes...")
                self.test_connector()
                time.sleep(180)

                self.execute(context, retries=retries + 1, max_retries=max_retries)
            else:
                raise AirflowException("Connector is not connected after testing and waiting.")

    def check_sync_status(self):
        """check the sync status of the connector"""
        url = f"{self.base_url}/{self.connector_id}"
        try:
            self.session = requests.session()
            self.session.auth = self.auth
            response = self.session.get(url=url, headers=self.headers)
            response.raise_for_status()
            sync_status = response.json()["data"]["status"]["sync_state"]
        except Exception as e:
            raise AirflowException(f"Error in getting sync status: {e}")

        return sync_status

    def check_connector_status(self):
        url = f"{self.base_url}/{self.connector_id}"
        connector_status = ""

        try:
            self.session = requests.session()
            self.session.auth = self.auth
            response = self.session.get(url=url, headers=self.headers)
            response.raise_for_status()
            connector_status = response.json()["data"]["status"]["setup_state"]
        except Exception as e:
            raise AirflowException(f"Error in getting connector status: {e}")

        return connector_status

    def test_connector(self):
        connector_status = ""
        url = f"{self.base_url}/{self.connector_id}/test"
        payload = {
            "trust_certificates": True,
            "trust_fingerlog.infos": True
        }

        try:
            self.session = requests.session()
            self.session.auth = self.auth
            response = self.session.post(url=url, headers=self.headers, json=payload)
            response.raise_for_status()
            connector_status = response.json()["data"]["status"]["setup_state"]
        except Exception as e:
            raise AirflowException(f"Error in testing connector: {e}")

        return connector_status
