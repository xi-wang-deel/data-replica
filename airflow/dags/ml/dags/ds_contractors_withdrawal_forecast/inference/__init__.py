import logging

from kubernetes.client import models as k8s

from airflow.decorators import dag, task
from airflow.providers.amazon.aws.operators.eks import EksPodOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from ml.dags.ds_projects.secrets import secrets_and_env_vars

from ml.config import dag_default_args, tags
from ml.dags.ds_contractors_withdrawal_forecast.config import DOCKER_IMAGE


dag_id = "ds_contractors_withdrawal_forecast_inference"


@dag(
    dag_id=dag_id,
    schedule="0 10 * * *",  # Daily at 10AM UTC
    default_args=dag_default_args,
    tags=tags,
    catchup=False,
)
def main():

    @task
    def start():
        logging.info("Staring ML Model Infer Workflow")

    inference = EksPodOperator(
        task_id="inference",
        pod_name="ds-contractors_withdrawal_forecast-inference-pod",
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
        cmds=["python", "main.py", "--infer", "INFER"],
        tolerations=[
            k8s.V1Toleration(
                key="airflow-mwaa-fleet",
                operator="Equal",
                value="true",
                effect="NoSchedule"
            )
        ],
    )

    create_table_daily_payout = SnowflakeOperator(
        task_id="create_table_daily_payout",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_daily_payout.sql"
    )

    create_table_daily_payin = SnowflakeOperator(
        task_id="create_table_daily_payin",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_daily_payin.sql"
    )

    create_table_monthly_payout = SnowflakeOperator(
        task_id="create_table_monthly_payout",
        snowflake_conn_id="snowflake_load_conn",
        sql="sql/create_table_monthly_payout.sql"
    )

    @task
    def end():
        logging.info("Finishing ML Model Infer Workflow")

    start() >> inference >> [create_table_daily_payout, create_table_daily_payin, create_table_monthly_payout] >> end()


main()
