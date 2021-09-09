import datetime
from airflow import DAG
# from airflow.sensors.external_task import ExternalTaskSensor
from airflow.operators.dummy_operator import DummyOperator

from dbt_utils import DbtTaskGenerator

default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021,8,1)
}

dag = DAG(
    'dbt_test',
    schedule_interval=None,
    default_args=default_args,
    description='TEST',
)

# wait_sensor = ExternalTaskSensor(
#     task_id='wait',
#     dag=dag,
#     external_dag_id='test_dag_wait',
#     # external_task_id='run_task',
#     # execution_delta=datetime.timedelta(days=1),
#     # poke_interval=30,
#     # check_existence=True,
#     # timeout=600,
#     # allowed_states=['success'],
#     # failed_states=['failed'],
#     # mode='poke',
# )

# t1 = DummyOperator(task_id='t1', dag=dag)
# t2 = DummyOperator(task_id='t2', dag=dag)
# t3 = DummyOperator(task_id='t3', dag=dag)
# t4 = DummyOperator(task_id='t4', dag=dag)

dbt_task = DbtTaskGenerator(dag=dag, tag='revenue') 

dbt_task.map_tasks(
    # upstream=[t1, t2] >> t3, 
    # downstream=t4
)
