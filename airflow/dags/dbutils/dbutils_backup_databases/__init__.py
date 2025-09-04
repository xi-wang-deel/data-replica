

import os
from airflow.decorators import dag
from airflow.utils.task_group import TaskGroup
from deel_custom_packages.utils.os_utils import get_current_folder_name
from dbutils.dbutils_backup_databases.utils import KubernetesJobOperatorWithWait, default_args
from deel_custom_packages.utils.slack_utils import dag_failure_callback, dag_success_callback
from kubernetes.client import models as k8s

# DAG Configuration
KUBERNETES_NAMESPACE = "backups"
CLUSTER_NAME = "deel-prod"

DEFAULT_SCHEDULE = "0 2 * * *"
SCHEDULE = os.environ.get("BACKUP_SCHEDULE", DEFAULT_SCHEDULE)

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
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-sorted-allfull-pg16"],
    },
    {
        "name": "cards",
        "daily_cronjob": "daily-backup-prod-cards-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-cards-allfull-pg16"],
    },
    {
        "name": "compensation_management",
        "daily_cronjob": "daily-backup-prod-compensation-management-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-comp-mgmt-allfull-pg16"],
    },
    {
        "name": "mail",
        "daily_cronjob": "daily-backup-prod-mail-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-mail-empty-pg16"],
    },
    {
        "name": "payments_orchestrator",
        "daily_cronjob": "daily-backup-prod-payments-orchestrator-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-pay-orch-allfull-pg16"],
    },
    {
        "name": "spicedb",
        "daily_cronjob": "daily-backup-prod-spicedb-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-spicedb-allfull-pg16"],
    },
    {
        "name": "time_and_attendance",
        "daily_cronjob": "daily-backup-prod-time-and-attendance-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-taa-allfull-pg16"],
    },
    {
        "name": "deel_it",
        "daily_cronjob": "daily-backup-prod-deel-it-pg16",
        "anonym_cronjobs": [
            "anonym-sf-cronjob-prod-deel-it-allfull-pg16",
            "anonym-sf-cronjob-prod-deel-it-empty-pg16"
        ]
    },
    {
        "name": "engage_plugins",
        "daily_cronjob": "daily-backup-prod-engage-plugins-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-engage-allfull-pg16"],
    },
    {
        "name": "general_ledger",
        "daily_cronjob": "daily-backup-prod-general-ledger-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-general-ledger-allfull-pg16"],
    },
    {
        "name": "wikijs",
        "daily_cronjob": "daily-backup-prod-wikijs-pg16",
        "anonym_cronjobs": ["anonym-sf-cronjob-prod-wikijs-allfull-pg16"],
    }
]


@dag(
    dag_id=get_current_folder_name(),
    default_args=default_args,
    schedule=SCHEDULE,
    description='Orchestrate multiple database backup jobs in Kubernetes',
    tags=['kubernetes', 'cronjob', 'database', 'backup', 'postgres', 'dba'],
    catchup=False,
    on_failure_callback=dag_failure_callback,
    on_success_callback=dag_success_callback,
)
def main():
    for db_config in BACKUP_CONFIGS:
        db_name = db_config["name"]
        daily_cronjob = db_config["daily_cronjob"]
        anonym_cronjobs = db_config["anonym_cronjobs"]

        with TaskGroup(group_id=f'backup_{db_name}'):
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

            for i, anonym_cronjob in enumerate(anonym_cronjobs):
                suffix = f"_{i+1}" if len(anonym_cronjobs) > 1 else ""

                anonym_task = KubernetesJobOperatorWithWait(
                    task_id=f'anonym_backup_{db_name}{suffix}',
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

                daily_task >> anonym_task


main()
