from airflow.decorators import dag, task
from airflow.providers.amazon.aws.operators.eks import EksPodOperator
from ml.dags.ds_projects.secrets import secrets_and_env_vars
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from datetime import timedelta, datetime
from kubernetes.client import models as k8s
import logging


default_args = {
    "owner": get_owner("data_science"),
    "depends_on_past": False,
    "start_date": datetime(2021, 9, 9),
    "retries": 1,
    "retry_delay": timedelta(minutes=10),
    "provide_context": True,
    "params": {
        "project": "test_runner",
        "pr_number": "00",
        "run_dev_image": True,
        "cmds": [],
    },
}


@dag(
    dag_id=get_current_folder_name(),
    schedule_interval=None,
    tags=["manual", "eks_pod_operator"],
    default_args=default_args,
    description="A simple DAG demonstrating EksPodOperator usage",
    start_date=datetime.now(),
    catchup=False,
)
def main():

    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info("starting DAG")

    @task
    def get_image_tag(**kwargs):
        repo = "974360507615.dkr.ecr.eu-west-1.amazonaws.com"
        if kwargs["params"]["run_dev_image"]:
            return f"{repo}/airflow-runners:dev-{kwargs['params']['project']}-{kwargs['params']['pr_number']}"
        else:
            return f"{repo}/airflow-runners:{kwargs['params']['project']}-{kwargs['params']['pr_number']}"

    @task
    def get_cmds(**kwargs) -> list:
        return kwargs["params"]["cmds"] or None

    t_pod_runner = EksPodOperator(
        task_id="ds-adhoc-project-runner",
        pod_name="ds-adhoc-pod",
        cluster_name="deel-prod",
        namespace="airflow-mwaa",
        labels={"dag": "ds_adhoc_project_runner"},
        image=get_image_tag(),
        service_account_name="airflow-mwaa-runner",
        in_cluster=False,
        on_finish_action="delete_pod",
        env_vars=secrets_and_env_vars(),
        get_logs=True,
        node_selector={"karpenter.sh/nodepool": "airflow-mwaa-fleet"},
        image_pull_policy="Always",
        tolerations=[k8s.V1Toleration(key="airflow-mwaa-fleet", operator="Equal", value="true", effect="NoSchedule")],
        cmds=get_cmds(),
        container_resources=k8s.V1ResourceRequirements(
            requests={'memory': '16Gi', 'cpu': '2'},
            limits={'memory': '20Gi', 'cpu': '4'}
        ),
        startup_timeout_seconds=600,
    )

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        logging.info("DAG run successfully.")

    start_task() >> t_pod_runner >> end_task()


main()
