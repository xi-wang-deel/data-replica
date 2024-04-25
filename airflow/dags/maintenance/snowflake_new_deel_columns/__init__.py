import logging
from datetime import datetime
from airflow import DAG
from airflow.operators.python import PythonOperator
# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from deel_custom_packages.operators.custom_snowflake_op import CustomSnowflakeOperator
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import snowflake_connection
from deel_custom_packages.utils.slack_utils import slack_alert, send_slack

NEW_COL_CONN = "slack_data_team_schema_changes_conn"

insert_sql = """
    insert into raw.public.deel_columns(
        table_schema,
        table_name,
        column_name
    )
"""
select_sql = """
    select
        s.table_schema,
        s.table_name,
        s.column_name
    from
        raw.information_schema.columns s
        left join raw.public.deel_columns t
            on s.table_schema = t.table_schema
            and s.table_name = t.table_name
            and s.column_name = t.column_name
    where
        s.table_catalog = 'RAW'
        and s.table_schema like 'DEEL%'
        and t.column_name is null
    order by 1, 2;
"""


def get_new_cols(**context):

    con = snowflake_connection()
    new_cols = con.cursor().execute(select_sql).fetchall()

    if not new_cols:
        logging.info("No new columns")
        return

    logging.info("There are {} new columns".format(len(new_cols)))

    if len(new_cols) == 1:
        slack_msg = ":snowflake: There is *{}* new column in Raw db:\n".format(
            len(new_cols)
        )
    else:
        slack_msg = ":snowflake: There are *{}* new columns in Raw db:\n".format(
            len(new_cols)
        )

    for i, row in enumerate(new_cols):
        if len(row) != 3:
            raise ValueError(f"Fetched a bad row: {new_cols[i]}")

        slack_msg += f"\t*{i +1}.*  {row[0]}.{row[1]}.*{row[2]}*\n".lower()

    slack_msg += "\n_Check raw.public.deel_columns for the full list_"

    return send_slack(slack_msg, context, NEW_COL_CONN)


default_args = {
    "owner": "Leo",
    "depends_on_past": False,
    "start_date": datetime(2021, 11, 23),
    "on_failure_callback": slack_alert,
}

dag = DAG(
    dag_id=get_current_folder_name(),  # snowflake_new_deel_columns
    schedule_interval="@daily",
    tags=["snowflake"],
    default_args=default_args,
    description="Check for new columns added to the Deel tables in Raw DB",
    catchup=False,
)

check_new_cols = PythonOperator(
    task_id="check_new_cols",
    dag=dag,
    python_callable=get_new_cols,
    provide_context=True,
)

# insert_new_cols = SnowflakeOperator(
#     task_id="insert_new_columns",
#     dag=dag,
#     snowflake_conn_id="snowflake_load_conn",
#     sql=insert_sql + select_sql,
# )
insert_new_cols = CustomSnowflakeOperator(
    task_id="insert_new_columns",
    dag=dag,
    script_type="query",
    sql=insert_sql + select_sql,
)

check_new_cols >> insert_new_cols
