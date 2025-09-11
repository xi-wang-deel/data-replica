import os
from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from deel_custom_packages.utils.airflow_utils import DatasetEnum
from deel_custom_packages.operators.k8s import CustomKubernetesJobOperatorWithWait
from deel_custom_packages.utils.slack_utils import dag_failure_callback, dag_success_callback
from kubernetes.client import models as k8s
from datetime import datetime, timedelta
from dag_owners.owners import get_owner
import logging
import yaml
import time

START_DATE = datetime(2025, 9, 4)
default_args = {
    'owner': get_owner('dba'),
    'start_date': START_DATE,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
    'retry_exponential_backoff': True,
    'max_retry_delay': timedelta(minutes=30),
}

# Kubernetes pod config
KUBERNETES_NAMESPACE = "backups"
CLUSTER_NAME = "deel-prod"
k8s_config = {
    'namespace': KUBERNETES_NAMESPACE,
    'image': 'bitnami/kubectl:latest',
    'get_logs': True,
    'cluster_name': CLUSTER_NAME,
    'in_cluster': False,
    'service_account_name': 'airflow-mwaa-dba',
    'node_selector': {"karpenter.sh/nodepool": "airflow-mwaa-fleet"},
    'image_pull_policy': "Always",
    'on_finish_action': "delete_pod",
    'tolerations': [
        k8s.V1Toleration(key="airflow-mwaa-fleet", operator="Equal", value="true", effect="NoSchedule")
    ],
}

DAG_PREFIX = "dbutils"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    db_backup_configs = yaml.safe_load(file)


def make_backup_dag(dag_id, dag_schedule, description, cronjob_name, outlet_dataset, job_type, task_k8s_config):
    @dag(
        dag_id=dag_id,
        default_args=default_args,
        schedule=dag_schedule,
        description=description,
        tags=['kubernetes', 'cronjob', 'database', 'backup', 'test', job_type],
        catchup=False,
        on_failure_callback=dag_failure_callback,
        on_success_callback=dag_success_callback,
    )
    def backup_dag():
        backup_task = CustomKubernetesJobOperatorWithWait(
            task_id=f'{job_type}_backup_task',
            pod_name=f'trigger-{cronjob_name}',
            cmds=['kubectl'],
            arguments=[
                'create', 'job',
                f'--from=cronjob/{cronjob_name}',
                f'{cronjob_name}-{{{{ ds_nodash }}}}'
            ],
            job_name=f'{cronjob_name}-{{{{ ds_nodash }}}}',
            **task_k8s_config
        )
        outlets = [DatasetEnum[outlet_dataset].value] if outlet_dataset else []

        @task(outlets=outlets)
        def end_task():
            time.sleep(60*3)
            logging.info(f"{job_type.title()} backup DAG run completed successfully.")
            return f"{job_type} backup completed at {{{{ ds }}}}"

        backup_task >> end_task()

    return backup_dag()


for backup_run in db_backup_configs:
    name = backup_run["name"]
    dag_id = f"{DAG_PREFIX}_{name}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue

    schedule = backup_run["schedule"]
    schedule_type = backup_run["schedule_type"]
    description = backup_run["description"]
    cronjob_name = backup_run["cronjob_name"]
    outlet_dataset = backup_run.get("outlet_dataset")
    job_type = backup_run.get("type", "daily")
    timeout = backup_run.get("timeout")

    if schedule_type == "Dataset":
        schedule_dataset = getattr(DatasetEnum, schedule).value
        dag_schedule = [schedule_dataset]
    elif schedule_type == "cron":
        dag_schedule = schedule
    else:
        raise ValueError("unknown_schedule_type")

    task_k8s_config = k8s_config.copy()
    if timeout:
        task_k8s_config['timeout'] = timeout

    globals()[dag_id] = make_backup_dag(
        dag_id, dag_schedule, description, cronjob_name,
        outlet_dataset, job_type, task_k8s_config
    )
