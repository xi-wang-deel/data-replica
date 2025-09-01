from datetime import datetime, timedelta
from kubernetes import client, config
from kubernetes.client.rest import ApiException
from typing import Optional
from airflow.providers.amazon.aws.operators.eks import EksPodOperator
from dag_owners.owners import get_owner
import time


START_DATE = datetime(2025, 8, 1)


class KubernetesJobOperatorWithWait(EksPodOperator):
    template_fields = ('job_name', 'namespace', 'arguments')

    def __init__(
        self,
        job_name: str,
        kube_config: Optional[str] = None,
        poke_interval: int = 30,
        timeout: int = 3600,
        *args, **kwargs
    ):
        super().__init__(*args, **kwargs)
        self.job_name = job_name
        self.kube_config = kube_config
        self.poke_interval = poke_interval
        self.timeout = timeout
        self.job_found = False

    def execute(self, context):
        # Call the parent's execute method to run the pod
        result = super().execute(context)

        # Then wait for the job to complete
        self._wait_for_job_completion(context)

        return result

    def _wait_for_job_completion(self, context):
        """Wait for the Kubernetes job to complete."""
        try:
            # Load Kubernetes configuration
            try:
                if self.kube_config:
                    config.load_kube_config(self.kube_config)
                else:
                    config.load_incluster_config()
            except Exception as e:
                self.log.warning(f"Failed to load Kubernetes config: {e}. Will try to proceed anyway.")

            batch_v1 = client.BatchV1Api()

            start_time = time.time()
            while True:
                try:
                    job = batch_v1.read_namespaced_job(self.job_name, self.namespace)
                    self.job_found = True
                    conditions = job.status.conditions or []
                    for condition in conditions:
                        if condition.type == "Complete" and condition.status == "True":
                            self.log.info(f"Job {self.job_name} succeeded.")
                            return
                        if condition.type == "Failed" and condition.status == "True":
                            raise Exception(f"Job {self.job_name} failed.")
                    self.log.info(f"Job {self.job_name} still running...")
                except ApiException as e:
                    if e.status == 404:
                        if self.job_found:
                            self.log.info(f"Job {self.job_name} no longer found after being seen — assuming success.")
                            return
                        else:
                            self.log.info(f"Job {self.job_name} not found yet.")
                    else:
                        self.log.error(f"API Exception: {e}")
                        raise

                if (time.time() - start_time) > self.timeout:
                    raise Exception(f"Timeout waiting for job {self.job_name} to complete.")

                time.sleep(self.poke_interval)
        except Exception as e:
            self.log.error(f"Error waiting for job {self.job_name}: {e}")
            raise


default_args = {
    'owner': get_owner('data_platform'),
    'start_date': START_DATE,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'retry_exponential_backoff': True,
    'max_retry_delay': timedelta(minutes=30),
}
