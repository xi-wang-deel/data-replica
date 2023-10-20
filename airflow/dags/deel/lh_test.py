import datetime
from airflow import DAG
from airflow.exceptions import AirflowException
from deel_custom_packages.utils.slack_utils import slack_alert, send_task_failure_alert
from pprint import pprint
from fivetran_provider.operators.fivetran import FivetranOperator


def test(**context):
    # pprint(context)
    # pprint(context.get("task_instance"))
    print("WHAT THE FUCK!!")
    pprint(context.get("task_instance").operator)
    pprint(context.get("task_instance").operator == "PythonOperator")
    pprint("python" in context.get("task_instance").operator.lower())
    pprint(context.get("task_instance").operator.lower())
    raise AirflowException


default_args = {
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime.datetime(2021, 8, 11),
    "on_failure_callback": slack_alert,
    "retries": 0,
    "retry_delay": datetime.timedelta(minutes=1),
    "sla": datetime.timedelta(minutes=120),
}


dag = DAG(
    dag_id="lh_test_slack_task_alert",
    schedule_interval=None,
    # tags=["raw", "fivetran", "deel_platform", "vitally"],
    default_args=default_args,
    description="Extract and load from deel databases",
    # sla_miss_callback=slack_miss_sla,
    max_active_runs=1,
    catchup=False,
)

# t = PythonOperator(
#     dag=dag,
#     task_id="test",
#     provide_context=True,
#     python_callable=test,
#     on_failure_callback=send_task_failure_alert,
# )
# testing to check if fivetran operator will throw exception to the right channel.
a = FivetranOperator(
    task_id="lh_test_fivetran_operator",
    fivetran_conn_id="fivetran_conn",
    connector_id="palm_continuallysssssssss",
    execution_timeout=datetime.timedelta(minutes=15),
    dag=dag,
    on_failure_callback=send_task_failure_alert,
)
a
