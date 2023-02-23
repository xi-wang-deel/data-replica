import datetime
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.operators.python import PythonOperator
from slack_utils import slack_alert
from snowflake_utils import (
    generate_individual_dev_environment,
    get_individual_dev_environment_prefixes,
)


default_args = {
    "owner": "Leo H",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
    "start_date": datetime.datetime(2023, 2, 22),
}

dag = DAG(
    dag_id="individual_dev_environments",
    schedule_interval="30 0 * * *",
    description="Generates individual dev environments for users with a row in raw.data_team.individual_environments",
    catchup=False,
    tags=["dev", "daily"],
    default_args=default_args,
)

prefixes = get_individual_dev_environment_prefixes()
dbs = Variable.get(
    "snowflake_dev_dbs", "transformation,analytics,outbound_integrations"
)
task_list = []
for prefix in prefixes:
    prefix = prefix[0]
    with TaskGroup(dag=dag, group_id=f"{prefix}_dbs") as group:
        for db in dbs.split(","):
            PythonOperator(
                dag=dag,
                python_callable=generate_individual_dev_environment,
                op_kwargs={"prefix": prefix, "db": db},
                task_id=f"generate_{prefix}_{db}",
            )
