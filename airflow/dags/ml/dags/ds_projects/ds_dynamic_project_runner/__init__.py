from airflow.decorators import dag, task
from airflow.providers.amazon.aws.operators.eks import EksPodOperator
from airflow.utils.dag_parsing_context import get_parsing_context
from ml.dags.ds_projects.secrets import secrets_and_env_vars
from dag_owners.owners import get_owner
from datetime import timedelta, datetime
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from kubernetes.client import models as k8s
import logging
import os
import yaml


DAG_PREFIX = "ds_project"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    configs = yaml.safe_load(file)

for config in configs:
    project_name = config["name"]
    dag_id = f"{DAG_PREFIX}_{project_name}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    # create required args
    schedule_interval = config["schedule_interval"]
    description = config["description"]
    image = f"974360507615.dkr.ecr.eu-west-1.amazonaws.com/airflow-runners:{project_name}-latest"

    default_args = {
        "owner": get_owner("data_science"),
        "depends_on_past": False,
        "start_date": datetime(2021, 9, 9),
        "retries": 1,
        "retry_delay": timedelta(minutes=10),
    }

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval,
        max_active_runs=1,
        catchup=False,
        tags=["ds", "eks", "dynamic_eks_dag"],
        default_args=default_args,
        description=description,
        on_failure_callback=dag_failure_callback,
    )
    def main():
        @task
        def start_task():
            """
            Dummy task to mark the beginning of the dag
            """
            logging.info(f"starting DAG for the {project_name} project")

        t_pod_runner = EksPodOperator(
            task_id=f"ds-{project_name}-project-runner",
            pod_name=f"ds-{project_name}-pod",
            cluster_name="deel-prod",
            namespace="airflow-mwaa",
            labels={"dag": dag_id},
            image=image,
            service_account_name="airflow-mwaa-runner",
            in_cluster=False,
            on_finish_action="delete_pod",
            env_vars=secrets_and_env_vars(),
            get_logs=True,
            node_selector={"karpenter.sh/nodepool": "airflow-mwaa-fleet"},
            image_pull_policy="Always",
            cmds=config.get('cmds', None),
            tolerations=[
                k8s.V1Toleration(key="airflow-mwaa-fleet", operator="Equal", value="true", effect="NoSchedule")
            ],
        )

        @task
        def end_task():
            """
            Dummy task to mark the end of the dag
            """
            logging.info("DAG run successfully.")

        start_task() >> t_pod_runner >> end_task()

    main()
