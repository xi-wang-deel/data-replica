import logging

from kubernetes.client import models as k8s

from airflow.decorators import dag, task

from airflow.providers.amazon.aws.operators.eks import EksPodOperator

from ml.dags.ds_projects.secrets import secrets_and_env_vars

from ml.config import dag_default_args, tags
from ml.dags.ds_contractors_withdrawal_forecast.config import DOCKER_IMAGE


dag_id = "ds_contractors_withdrawal_forecast_training"


@dag(
    dag_id=dag_id,
    schedule="0 6 7 * *",  # Once a month 6AM-UTC at 7th of month
    default_args=dag_default_args,
    tags=tags,
    catchup=False,
)
def main():

    @task
    def start():
        logging.info("Staring ML Model Trining Workflow")

    train = EksPodOperator(
        task_id="train",
        pod_name="ds-contractors_withdrawal_forecast-training-pod",
        cluster_name="deel-prod",
        namespace="airflow-mwaa",
        labels={"dag": dag_id},
        image=DOCKER_IMAGE,
        service_account_name="airflow-mwaa-runner",
        in_cluster=False,
        on_finish_action="delete_pod",
        env_vars=secrets_and_env_vars(),
        get_logs=True,
        node_selector={"karpenter.sh/nodepool": "airflow-mwaa-fleet"},
        image_pull_policy="Always",
        cmds=["python", "main.py", "--train", "TRAIN"],
        tolerations=[
            k8s.V1Toleration(
                key="airflow-mwaa-fleet",
                operator="Equal",
                value="true",
                effect="NoSchedule"
            )
        ],
    )

    @task
    def end():
        logging.info("Finishing ML Model Training Workflow")

    start() >> train >> end()


main()
