from datetime import datetime, timedelta
from airflow import DAG
from airflow.models import Variable
from airflow.utils.task_group import TaskGroup
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from fivetran_provider.operators.fivetran import FivetranOperator
from fivetran_provider.sensors.fivetran import FivetranSensor

from slack_utils import slack_alert
from zendesk_utils import ZendeskApiOperator
from dbt_utils import DbtTaskGenerator
from playvox import PlayvoxOperator

"""
To rerun a given ticket set var zendesk_api_rerun_ticket_id.
The ZendeskApiOperator sets an env variable with the copy query.
The variable name is: "zd_copy_{dataset}"
"""

default_args = {
    'depends_on_past': False,
    'start_date': datetime(2021, 9, 21),
    'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=1),
}

dag = DAG(
    dag_id='customer_service',
    schedule_interval='*/10 * * * *',
    tags=['zendesk', 'playvox', 'fivetran', 'api', 'dbt'],
    default_args=default_args,
    description='Fetch zendesk and playvox data and create data models',
    catchup=False,
)

fivetran_group = TaskGroup(group_id='fivetran', dag=dag)
zd_audit_group = TaskGroup(group_id='zd_audits', dag=dag)
zd_link_group = TaskGroup(group_id='zd_links', dag=dag)
playvox_group = TaskGroup(group_id='playvox_evaluations', dag=dag)

stage_zendesk = FivetranOperator(
    task_id='stage_zendesk',
    fivetran_conn_id='fivetran_conn',
    connector_id='peach_dispatched',
    task_group=fivetran_group,
    dag=dag
)

zendesk_sensor = FivetranSensor(
    task_id='zendesk_sensor',
    fivetran_conn_id='fivetran_conn',
    connector_id='peach_dispatched',
    poke_interval=5,
    task_group=fivetran_group,
    dag=dag
)

zd_audits = ZendeskApiOperator(
    task_id='fetch_audit_history',
    dataset='audits',
    task_group=zd_audit_group,
    dag=dag,
)

stage_audits = SnowflakeOperator(
    task_id='stage_audits_api', 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get('zd_copy_audits'),
    task_group=zd_audit_group,
    dag=dag
)

zd_jira_links = ZendeskApiOperator(
    task_id='fetch_jira_links',
    dataset='jira_links',
    task_group=zd_link_group,
    dag=dag,
)

stage_links = SnowflakeOperator(
    task_id='stage_links_api', 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get('zd_copy_jira_links'),
    task_group=zd_link_group,
    dag=dag
)

playvox_evaluations = PlayvoxOperator(
    task_id='fetch_playvox_evaluations',
    task_group=playvox_group,
    dag=dag,
)

stage_playvox_evaluations= SnowflakeOperator(
    task_id='stage_playvox_group', 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get('playvox_copy_evaluations'),
    task_group=playvox_group,
    dag=dag
)

upstream = {
    'zendesk_support': zendesk_sensor, 
    'zendesk_api_audits': stage_audits,
    'zendesk_api_links': stage_links,
    'playxov_api_evaluations': stage_playvox_evaluations,
}

dbt_tasks = DbtTaskGenerator(
    dag=dag,
    tag=upstream.keys()
)

stage_zendesk >> zendesk_sensor
zd_audits >> stage_audits
zd_jira_links >> stage_links
playvox_evaluations >> stage_playvox_evaluations
dbt_tasks.map_tasks(upstream=upstream)