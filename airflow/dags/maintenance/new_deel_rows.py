import logging
from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from snowflake_utils import snowflake_connection
from slack_utils import (
    slack_alert, 
    send_slack
)

# Check changes to row counts specific tables in Raw DB
# jobtitles, seniority

NEW_COL_CONN = 'slack_data_team_schema_changes_conn'

select_sql = """
    with row_counts as (
        select
            'public' as table_schema,
            'jobtitles' as table_name,
            count(*) as row_count
        from raw.deel_public.jobtitles
        union all
        select
            'public' as table_schema,
            'seniority' as table_name,
            count(*) as row_count
        from raw.deel_public.seniority
    )

    select 
        a.table_schema,
        a.table_name,
        a.row_counts
    from
        row_counts a
        left join raw.public.deel_rows b
            on a.table_schema = b.table_schema
            and a.table_name = b.table_name
            and a.row_counts = b.row_counts
    where b.row_counts is null
"""

def get_new_rows(**context):

    con = snowflake_connection()
    new_rows = con.cursor().execute(select_sql).fetchall()

    if not new_rows:
        logging.info('No change in row numbers')
        return 

    if len(new_rows) == 1:
        slack_msg = ':snowflake: There is *{}* table with row changes in Raw db:\n'.format(len(new_rows))
    else:
        slack_msg = ':snowflake: There are *{}* tables with row changes in Raw db:\n'.format(len(new_rows))

    for i, row in enumerate(new_rows):
        if len(row) != 3:
            raise ValueError(f'Fetched a bad row: {new_rows[i]}')

        slack_msg += f'\t*{i +1}.*  {row[0]}.{row[1]} - *{row[2]} total rows*\n'.lower()

    slack_msg += '\n_Check raw.public.deel_rows for the full list_'

    return send_slack([{'message': slack_msg, 'connection': NEW_COL_CONN}], context)


default_args = {
    'owner':'Anthony',
    'depends_on_past': False,
    'start_date': datetime(2022, 3, 23),
    'on_failure_callback': slack_alert,
}

dag = DAG(
    dag_id='new_deel_rows',
    schedule_interval='@daily',
    tags=['snowflake'],
    default_args=default_args,
    description='Check for new rows added to the specific tracking tables in Raw DB',
    catchup=False,
)

check_new_rows = PythonOperator(
    task_id='check_new_rows',
    dag=dag, 
    python_callable=get_new_rows,
    provide_context=True,
)
