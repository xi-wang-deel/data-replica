import os
import logging
from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from deel_custom_packages.operators.k8s import CustomKubernetesJobOperatorWithWait
from deel_custom_packages.utils.slack_utils import dag_failure_callback
from kubernetes.client import models as k8s
from datetime import datetime
from dag_owners.owners import get_owner
import yaml
from airflow.models import DagRun, Variable
from airflow.utils.state import State
from airflow.utils.db import provide_session
from airflow.operators.python import ShortCircuitOperator
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

START_DATE = datetime(2025, 9, 18)
default_args = {
    'owner': get_owner('dba'),
    'start_date': START_DATE,
    'retries': 0,
}

# Kubernetes pod config
KUBERNETES_NAMESPACE = "backups"
CLUSTER_NAME = "deel-prod"
k8s_config = {
    'namespace': KUBERNETES_NAMESPACE,
    'image': 'public.ecr.aws/deel/aws-cli-kubectl-helm:latest',
    'get_logs': True,
    'cluster_name': CLUSTER_NAME,
    'in_cluster': False,
    'service_account_name': 'airflow-mwaa-dba',
    'node_selector': {"karpenter.sh/nodepool": "airflow-mwaa-fleet"},
    'image_pull_policy': "Always",
    'on_finish_action': "delete_pod",
    'startup_timeout_seconds': 600,
    'tolerations': [
        k8s.V1Toleration(key="airflow-mwaa-fleet", operator="Equal", value="true", effect="NoSchedule")
    ],
}

DAG_PREFIX = "backup"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    db_backup_configs = yaml.safe_load(file)


def make_daily_backup_dag(dag_id, dag_schedule, description, cronjob_name,
                          job_type, task_k8s_config, anonym_backup_dag_names, poke_interval, timeout):
    # Convert dependent DAG names to full DAG IDs (only if there are any)
    if anonym_backup_dag_names:
        anonym_backup_dag_ids = [f"{DAG_PREFIX}_{name}" for name in anonym_backup_dag_names]
    else:
        anonym_backup_dag_ids = []

    @dag(
        dag_id=dag_id,
        default_args=default_args,
        schedule=dag_schedule,
        description=description,
        tags=['kubernetes', 'cronjob', 'database', 'backup', 'test', job_type],
        catchup=False,
        on_failure_callback=dag_failure_callback,
    )
    def daily_backup_dag():
        # Main backup task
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
            poke_interval=poke_interval,
            timeout=timeout,
            **task_k8s_config
        )

        @task
        def store_backup_date(**context):
            execution_date = context['ds']
            Variable.set(f"latest_{dag_id}_backup_date", execution_date)
            logging.info(f"Stored daily backup date for {dag_id}: {execution_date}")
            return execution_date

        backup_date_task = store_backup_date()
        backup_task >> backup_date_task

        # Only create dependent DAG triggers if there are any dependents
        if anonym_backup_dag_ids:
            logging.info(f"DAG {dag_id} has {len(anonym_backup_dag_ids)} dependent DAGs: {anonym_backup_dag_ids}")

            # For each dependent DAG, create a separate check and trigger
            for dep_dag_id in anonym_backup_dag_ids:
                def create_check_function(dag_id_to_check):
                    @provide_session
                    def check_dag_not_running(session=None, **context):
                        running_dags = session.query(DagRun).filter(
                            DagRun.dag_id == dag_id_to_check,
                            DagRun.state.in_([State.RUNNING, State.QUEUED])
                        ).count()
                        if running_dags > 0:
                            logging.info(f"DAG {dag_id_to_check} is running. Skipping trigger.")
                            return False
                        else:
                            logging.info(f"DAG {dag_id_to_check} is not running. Proceeding with trigger.")
                            return True
                    return check_dag_not_running

                # Create check for this specific DAG
                check_dag = ShortCircuitOperator(
                    task_id=f'check_{dep_dag_id}_not_running',
                    python_callable=create_check_function(dep_dag_id),
                    provide_context=True
                )

                # Create trigger for this specific DAG
                trigger_dag = TriggerDagRunOperator(
                    task_id=f'trigger_{dep_dag_id}',
                    trigger_dag_id=dep_dag_id,
                    conf={
                        'parent_execution_date': '{{ ds }}',
                        'parent_dag_id': dag_id
                    },
                    reset_dag_run=True,
                    wait_for_completion=False,
                )

                # Set up dependencies for this specific DAG
                backup_date_task >> check_dag >> trigger_dag
        else:
            logging.info(f"DAG {dag_id} has no dependent DAGs configured. Running as standalone daily backup.")

    return daily_backup_dag()


def make_anonym_backup_dag(dag_id, description, cronjob_name, job_type, task_k8s_config, poke_interval, timeout):
    @dag(
        dag_id=dag_id,
        default_args=default_args,
        schedule=None,
        description=description,
        tags=['kubernetes', 'cronjob', 'database', 'backup', 'test', job_type],
        catchup=False,
        on_failure_callback=dag_failure_callback,
    )
    def anonym_backup_dag():
        @task
        def get_backup_date(**context):
            # First check if triggered by parent DAG
            if context['dag_run'].conf and 'parent_execution_date' in context['dag_run'].conf:
                backup_date = context['dag_run'].conf['parent_execution_date']
                parent_dag_id = context['dag_run'].conf.get('parent_dag_id', None)

                if parent_dag_id:
                    logging.info(f"Using date from parent DAG {parent_dag_id}: {backup_date}")
                else:
                    logging.info(f"Using date from parent DAG: {backup_date}")

                return backup_date

            # If not triggered by parent, try to find latest backup date
            try:
                for config in db_backup_configs:
                    if config.get("type") == "daily":
                        daily_dag_id = f"{DAG_PREFIX}_{config['name']}"
                        try:
                            backup_date = Variable.get(f"latest_{daily_dag_id}_backup_date")
                            logging.info(f"Using date from Variable latest_{daily_dag_id}_backup_date: {backup_date}")
                            return backup_date
                        except (KeyError, ValueError) as e:
                            logging.debug(f"Variable latest_{daily_dag_id}_backup_date not found or invalid: {e}")
                            continue

                # Fallback to generic variable
                backup_date = Variable.get("latest_daily_backup_date")
                logging.info(f"Using date from generic Variable: {backup_date}")
                return backup_date
            except KeyError:
                backup_date = context['ds']
                logging.info(f"No backup date variable found, using current execution date: {backup_date}")
                return backup_date
            except Exception as e:
                backup_date = context['ds']
                logging.info(
                    f"Error retrieving backup date variable: {str(e)}. "
                    f"Using current execution date: {backup_date}"
                )
                return backup_date

        @task
        def generate_job_name(**context):
            # Check if this is a manual run (not triggered by parent)
            is_manual = not (context['dag_run'].conf and 'parent_execution_date' in context['dag_run'].conf)

            backup_date = context['ti'].xcom_pull(task_ids="get_backup_date").replace("-", "")

            if is_manual:
                job_name = f"{cronjob_name}-manual"
                logging.info(f"Manual run detected, using job name: {job_name}")
            else:
                job_name = f"{cronjob_name}-{backup_date}"
                logging.info(f"Triggered run detected, using job name: {job_name}")

            return job_name

        backup_date = get_backup_date()
        job_name = generate_job_name()

        backup_task = CustomKubernetesJobOperatorWithWait(
            task_id=f'{job_type}_backup_task',
            pod_name=f'trigger-{cronjob_name}',
            cmds=['kubectl'],
            arguments=[
                'create', 'job',
                f'--from=cronjob/{cronjob_name}',
                '{{ ti.xcom_pull(task_ids="generate_job_name") }}'
            ],
            job_name='{{ ti.xcom_pull(task_ids="generate_job_name") }}',
            poke_interval=poke_interval,
            timeout=timeout,
            **task_k8s_config
        )

        @task
        def end_task():
            logging.info(f"{job_type.title()} backup DAG run completed successfully.")
            return f"{job_type} backup completed at {{{{ ds }}}}"

        # Set up task dependencies
        backup_date >> job_name >> backup_task >> end_task()

    return anonym_backup_dag()


# Separate DAGs by type
daily_dags = []
anonym_backup_dags = []

for backup_run in db_backup_configs:
    name = backup_run["name"]
    dag_id = f"{DAG_PREFIX}_{name}"
    if backup_run.get("type") == "daily":
        daily_dags.append((backup_run, dag_id))
    else:
        anonym_backup_dags.append((backup_run, dag_id))

# Create dependent DAGs first
for backup_run, dag_id in anonym_backup_dags:
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    description = backup_run["description"]
    cronjob_name = backup_run["cronjob_name"]
    job_type = backup_run.get("type", "dependent")
    poke_interval = backup_run.get("poke_interval", 120)
    timeout = backup_run.get("timeout", 43200)
    task_k8s_config = k8s_config.copy()
    globals()[dag_id] = make_anonym_backup_dag(
        dag_id, description, cronjob_name, job_type, task_k8s_config, poke_interval, timeout
    )

# Create daily backup DAGs (with or without dependent DAGs)
for backup_run, dag_id in daily_dags:
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue
    schedule = backup_run["schedule"]
    description = backup_run["description"]
    cronjob_name = backup_run["cronjob_name"]
    job_type = backup_run.get("type", "daily")
    poke_interval = backup_run.get("poke_interval", 120)
    timeout = backup_run.get("timeout", 43200)

    # Get the list of dependent DAGs to trigger from the config
    # This will be an empty list if no triggers are specified
    anonym_backup_dag_names = backup_run.get("triggers", [])

    task_k8s_config = k8s_config.copy()
    globals()[dag_id] = make_daily_backup_dag(
        dag_id, schedule, description, cronjob_name, job_type, task_k8s_config, anonym_backup_dag_names,
        poke_interval, timeout
    )
