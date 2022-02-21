# import datetime
# from airflow import DAG
# from airflow.models import Variable
# from airflow.sensors.external_task import ExternalTaskSensor

# from dbt_utils import DbtTaskGenerator
# from slack_utils import slack_alert


# default_args = {
#     'depends_on_past': False,
#     'start_date': datetime.datetime(2022, 1, 14),
#     'on_failure_callback': slack_alert,
#     'retries': 2,
#     'retry_delay': datetime.timedelta(minutes=1),
# }
# dbt_tags = Variable.get('dbt_hourly_tags').split(',')

# dag = DAG(
#     dag_id='deel_models',
#     schedule_interval='@hourly',
#     tags=dbt_tags,
#     default_args=default_args,
#     description='Refresh Deel related models',
#     catchup=False,
# )

# wait_for_load = ExternalTaskSensor(
#     dag=dag,
#     task_id='wait_for_load',
#     external_dag_id='elt_deel_databases',
#     timeout=60*60,
# )

# dbt_tasks = DbtTaskGenerator(
#     dag=dag,
#     tag=dbt_tags
# )
# dbt_tasks.map_tasks(upstream=wait_for_load)