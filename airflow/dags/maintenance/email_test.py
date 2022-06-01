from datetime import datetime
from airflow import DAG
from airflow.operators.email import EmailOperator

default_args = {
    'depends_on_past': False,
    'wait_for_downstream': False,
    'max_active_runs': 1,
    'start_date': datetime(2021, 8, 11),
    'email': ['leonardo.chacin@deel.com', 'amit@deel.com'],
    'email_on_failure': True,
    'email_on_success': True,
    'retries': 0,
}

dag = DAG(
    dag_id='email_test',
    schedule_interval=None,
    default_args=default_args,
    catchup=False,
)

EmailOperator(
    task_id='send_email',
    to='leonardo.chacin@deel.com',
    subject='Airflow Test',
    html_content='This is a test',
    conn_id='email_conn',
    dag=dag
)

EmailOperator(
    task_id='send_email_no_conn',
    to='leonardo.chacin@deel.com',
    subject='Airflow Test',
    html_content='This is another test with no connection',
    dag=dag
)


from airflow.operators.email_operator import EmailOperator
EmailOperator(
        task_id='send_email_operator',
        to='leonardo.chacin@deel.com',
        subject='Airflow Test',
        html_content='This is another test email_operator',
        conn_id='email_conn',
        dag=dag
    )

EmailOperator(
        task_id='send_another_email_operator',
        to='leonardo.chacin@deel.com',
        subject='Airflow Test',
        html_content='This is another test email_operator no connection',
        dag=dag
    )