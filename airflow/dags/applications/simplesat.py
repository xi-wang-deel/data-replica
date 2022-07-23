from datetime import datetime, timedelta
import os
from airflow.models import Variable
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from simplesat import SimplesatApiOperator
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG


default_args = {
    'depends_on_past': False,
    'start_date': datetime(2022, 7, 21),
    # 'on_failure_callback': slack_alert,
    'retries': 1,
    'retry_delay': timedelta(minutes=1),
}

SIMPLESET_WORKERS = int(Variable.get('SIMPLESET_WORKERS', '10'))
raw_db = os.getenv('SNOWFLAKE_RAW_DB', 'RAW') 

dag = DAG(
    dag_id='read_simplesat_api',
    schedule_interval='@hourly',
    tags=['simplesat', 'api', 'dbt'],
    default_args=default_args,
    description='Fetch simplesat data and create data models',
    max_active_runs=1,
    catchup=False,
)
truncate_raw = SnowflakeOperator(
        task_id='truncate_raw',
        snowflake_conn_id='snowflake_load_conn',
        sql=f"truncate {raw_db}.API.SIMPLESAT_API_DATA",
        dag=dag
    )

dbt_build = BashOperator(
    dag=dag,
    task_id='dbt_build',
    bash_command=f'dbt --use-experimental-parser --no-write-json build -s tag:vitally_api {DBT_CONFIG}'
)

for i in range(1, SIMPLESET_WORKERS+1):
    task_name = 'fetch_endpoints_' + str(i)
    api_task = SimplesatApiOperator(
        task_id=task_name,
        task_num=i,
        dag=dag)
    stage_sql = f"""
    use schema {raw_db}.api; 
    copy into {raw_db}.api.SIMPLESAT_API_DATA("ID","CREATED","QUESTION_ID","QUESTION_MODIFIED","QUESTION_TITLE","QUESTION_METRIC","QUESTION_TYPE","SENTIMENT","CHANNEL","CUSTOMER_ID","CUSTOMER_MODIFIED","CUSTOMER_NAME","CUSTOMER_EMAIL","CUSTOMER_COMPANY_NAME","TICKET_ID","TICKET_EXTERNAL_ID","TICKET_SUBJECT","TICKET_COLLABORATORS_0_ROLE","TICKET_COLLABORATORS_0_TEAM_MEMBER_ID","TICKET_COLLABORATORS_0_TEAM_MEMBER_NAME","TICKET_COLLABORATORS_0_TEAM_MEMBER_EMAIL","TICKET_COLLABORATORS_0_TEAM_MEMBER_EXTERNAL_ID","TICKET_TEAM_MEMBER_ID","TICKET_TEAM_MEMBER_NAME","TICKET_TEAM_MEMBER_EMAIL","TICKET_TEAM_MEMBER_EXTERNAL_ID","TICKET_CUSTOM_ATTRIBUTES_ZENDESK_CHANNEL","IP_ADDRESS","IS_PRIMARY","RATING","SURVEY_ID","SURVEY_MODIFIED","SURVEY_NAME","SESSION","ANSWER_LABEL","MODIFIED","REASON","FOLLOW_UP_ANSWER_ID","FOLLOW_UP_ANSWER_MODIFIED","FOLLOW_UP_ANSWER_COMMENT","FOLLOW_UP_ANSWER_QUESTION_ID","FOLLOW_UP_ANSWER_QUESTION_MODIFIED","FOLLOW_UP_ANSWER_QUESTION_TITLE","FOLLOW_UP_ANSWER_QUESTION_TYPE","CUSTOMER","COMMENT") 
    from @s3_stage/SIMPLESAT_API_DATA_{str(i)}.csv file_format = (format_name = csv_format skip_header = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');
    """
    stage_task = SnowflakeOperator(
        task_id='stage_data_' + str(i),
        snowflake_conn_id='snowflake_load_conn',
        sql=stage_sql,
        dag=dag
    )
    truncate_raw >> api_task >> stage_task >> dbt_build


