import datetime
import logging
from airflow.models import Variable
from airflow import DAG
from airflow.operators.python import PythonOperator

from slack_utils import (
    slack_alert,
    send_slack
)
from snowflake_utils import snowflake_connection

CONN_TERMINATIONS = 'slack_termination_notes'

default_args = {
    'owner': 'Bilal',
    'depends_on_past': False,
    'start_date': datetime.datetime(2022, 7, 13),
    "email_on_failure": False,
    'on_failure_callback': slack_alert,
}


def main(**context):
    query = """
        select count(1)
    from "TRANSFORMATION"."DBT_VITALLY"."VITALLY_API_NOTES"
    where category_id = 'bffe9043-761e-4ed6-bf84-37f63fd666df'
    """
    curr_count = 0
    prev_count = int(Variable.get('VITALLY_API_NOTES_COUNT'))
    logging.info('The previous count is -> ' + str(prev_count))

    logging.info("The query -> " + query)

    with snowflake_connection('dbt') as con:
        results = con.cursor().execute(query).fetchall()
        curr_count = results[0][0]
        logging.info('The current count is -> ' + str(curr_count))

    diff = curr_count - prev_count
    if diff > 0:
        slack_msg = ':alert: *{}* New Api Termination Notes Found in TRANSFORMATION.DBT_VITALLY.VITALLY_API_NOTES'.format(
            diff)
        Variable.set('VITALLY_API_NOTES_COUNT', curr_count)
        logging.info("Sending Alert to slack ")
        send_slack(slack_msg, context, CONN_TERMINATIONS)


dag = DAG(
    'vitally_termination_notes_alert',
    schedule_interval=None, # '*/5 * * * *',
    tags=["alert"],
    default_args=default_args,
    description='Sends alerts to #termination-notes channel regarding new terminations',
    catchup=False,
)

find_terminations = PythonOperator(
    task_id='find_terminations',
    dag=dag,
    python_callable=main,
    provide_context=True,
)

find_terminations
