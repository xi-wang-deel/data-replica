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
    'retry_delay': timedelta(minutes=1.5),
}

dag = DAG(
    dag_id='zendesk_refresh_temp',
    schedule_interval=None,
    tags=['zendesk', 'fivetran', 'api', 'dbt'],
    default_args=default_args,
    description='Generate, test and store zendesk support tickets',
    catchup=False,
)

fivetran_group = TaskGroup(group_id='fivetran', dag=dag)
zd_audit_group = TaskGroup(group_id='zd_audits', dag=dag)
zd_link_group = TaskGroup(group_id='zd_links', dag=dag)

# stage_zendesk = FivetranOperator(
#     task_id='stage_zendesk',
#     fivetran_conn_id='fivetran_conn',
#     connector_id='peach_dispatched',
#     task_group=fivetran_group,
#     dag=dag
# )

# zendesk_sensor = FivetranSensor(
#     task_id='zendesk_sensor',
#     fivetran_conn_id='fivetran_conn',
#     connector_id='peach_dispatched',
#     poke_interval=5,
#     task_group=fivetran_group,
#     dag=dag
# )

# zd_audits = ZendeskApiOperator(
#     task_id='fetch_audit_history',
#     dataset='audits',
#     task_group=zd_audit_group,
#     dag=dag,
# )

# stage_audits = SnowflakeOperator(
#     task_id='stage_api', 
#     snowflake_conn_id='snowflake_load_conn', 
#     sql=Variable.get('zd_audits'),
#     task_group=zd_audit_group,
#     dag=dag
# )

zd_jira_links = ZendeskApiOperator(
    task_id='fetch_jira_links',
    dataset='jira_links',
    task_group=zd_link_group,
    dag=dag,
)

stage_links = SnowflakeOperator(
    task_id='stage_api', 
    snowflake_conn_id='snowflake_load_conn', 
    sql=Variable.get('zd_copy_jira_links'),
    task_group=zd_audit_group,
    dag=dag
)
# TODO: Need to renme the tag zendesk_api to zendesk_api_audits
zendesk_tasks = DbtTaskGenerator(
    dag=dag,
    tag='zendesk_api_links' #['zendesk_support', 'zendesk_api_audits', 'zendesk_api_links']
)

# stage_zendesk >> zendesk_sensor
# zd_audits >> stage_audits
zd_jira_links >> stage_links
zendesk_tasks.map_tasks(
    upstream={
        # 'zendesk_support': zendesk_sensor, 
        # 'zendesk_api_audits': stage_audits,
        'zendesk_api_links': stage_links
    }
)