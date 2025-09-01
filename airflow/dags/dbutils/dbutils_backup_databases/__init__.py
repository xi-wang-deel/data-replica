

from airflow.decorators import dag
from deel_custom_packages.utils.os_utils import get_current_folder_name
from dbutils.dbutils_backup_databases.utils import KubernetesJobOperatorWithWait, default_args
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from kubernetes.client import models as k8s

# DAG Configuration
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
    'labels': {"dag": get_current_folder_name()},
    'on_finish_action': "delete_pod",
    'tolerations': [
        k8s.V1Toleration(key="airflow-mwaa-fleet", operator="Equal", value="true", effect="NoSchedule")
    ],
}

# Database backup configurations
BACKUP_CONFIGS = [
    {
        "name": "sorted",
        "daily_cronjob": "daily-backup-prod-sorted-pg16",
        "anonym_cronjob": "anonym-sf-cronjob-prod-sorted-allfull-pg16",
    },
]


@dag(
    dag_id=get_current_folder_name(),
    default_args=default_args,
    schedule="0 2 * * *",
    description='Orchestrate multiple database backup jobs in Kubernetes',
    tags=['kubernetes', 'cronjob', 'database', 'backup', 'postgres'],
    on_failure_callback=dag_failure_callback,
    catchup=False,
)
def main():
    # Dictionary to store tasks for dependency setup
    daily_tasks = {}
    anonym_tasks = {}

    # Create tasks dynamically for each database
    for db_config in BACKUP_CONFIGS:
        db_name = db_config["name"]
        daily_cronjob = db_config["daily_cronjob"]
        anonym_cronjob = db_config["anonym_cronjob"]

        # Create daily backup task
        daily_task = KubernetesJobOperatorWithWait(
            task_id=f'daily_backup_{db_name}',
            pod_name=f'trigger-{daily_cronjob}',
            cmds=['kubectl'],
            arguments=[
                'create',
                'job',
                f'--from=cronjob/{daily_cronjob}',
                f'{daily_cronjob}-{{{{ ds_nodash }}}}'
            ],
            job_name=f'{daily_cronjob}-{{{{ ds_nodash }}}}',
            **k8s_config
        )
        daily_tasks[db_name] = daily_task

        # Create anonymization task
        anonym_task = KubernetesJobOperatorWithWait(
            task_id=f'anonym_backup_{db_name}',
            pod_name=f'trigger-{anonym_cronjob}',
            cmds=['kubectl'],
            arguments=[
                'create',
                'job',
                f'--from=cronjob/{anonym_cronjob}',
                f'{anonym_cronjob}-{{{{ ds_nodash }}}}'
            ],
            job_name=f'{anonym_cronjob}-{{{{ ds_nodash }}}}',
            **k8s_config
        )
        anonym_tasks[db_name] = anonym_task

        # Set dependencies for each database
        daily_tasks[db_name] >> anonym_tasks[db_name]


main()
