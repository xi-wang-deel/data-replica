import datetime
from airflow import DAG
from airflow.utils.task_group import TaskGroup
from datetime import timedelta
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from deel_custom_packages.utils.dbt_utils import DbtTaskGenerator
from deel_custom_packages.utils.slack_utils import slack_alert


default_args = {
    "owner": "Leo",
    "depends_on_past": False,
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=5),
    "start_date": datetime.datetime(2021, 10, 21),
}

dag = DAG(
    dag_id="OKRs",
    default_args=default_args,
    schedule_interval="30 */6 * * *",
    tags=["OKRs", "fivetran"],
    description="Load raw data and run related dbt models",
    catchup=False,
)

load_group = TaskGroup(group_id="Fivetran", dag=dag)

stage_kpis = FivetranOperator(
    task_id="stage_KPIs",
    fivetran_conn_id="fivetran_conn",
    connector_id="doth_engraver",
    task_group=load_group,
    dag=dag,
)

kpis_sensor = FivetranSensor(
    task_id="KPIs_sensor",
    fivetran_conn_id="fivetran_conn",
    connector_id="doth_engraver",
    poke_interval=5,
    task_group=load_group,
    dag=dag,
)

stage_kpis >> kpis_sensor

kpi_tasks = DbtTaskGenerator(dag=dag, tag="okr")
kpi_tasks.map_tasks(upstream=kpis_sensor)
