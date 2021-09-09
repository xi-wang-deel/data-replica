import time
import datetime

from airflow import DAG
from airflow.operators.python import PythonOperator
# from airflow.operators.trigger_dagrun import TriggerDagRunOperator

def main():
    secs = 5
    print(f'Running a dag and sleeping for {secs} secs.')
    time.sleep(secs)
    print('Done')
    return


default_args = {
    'owner':'Leo',
    'depends_on_past': False,
    'start_date': datetime.datetime(2021,8,1)
}

dag = DAG(
    'dbt_test_wait',
    schedule_interval=None,
    default_args=default_args,
)

run_task = PythonOperator(
    task_id='run_task', 
    dag=dag, 
    python_callable=main,
)

# run_other = TriggerDagRunOperator(
#     task_id='run_other',
#     dag=dag,
#     trigger_dag_id='dbt_test',
#     reset_dag_run=True,
# )

# run_task >> run_other