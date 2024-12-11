import os
from airflow import DAG
from datetime import datetime, timedelta

# from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from airflow.models import Variable
from airflow.operators.python import PythonOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.snowflake_utils import (
    get_last_updated_at,
    snowflake_connection,
)


UNLOAD_TABLES = [
    {"table": "copy_history", "date_col": "last_load_time"},
    {"table": "sessions", "date_col": "created_on"},
    {"table": "access_history", "date_col": "query_start_time"},
    {"table": "query_history", "date_col": "start_time", "start_date": "2024-01-28"},
]


default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "wait_for_downstream": False,
    "start_date": datetime(2024, 1, 29),
    "on_failure_callback": slack.send_dag_failure_alert,
    "sla": timedelta(minutes=120),
    "catchup": False,
    "max_active_runs": 1,
}


def get_audit_dates():
    """Fetches the last dates from the audit table."""
    db = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB")
    if Variable.get("is_prod") == "false":
        db = "DEV_" + db
    sql = f"""
        SELECT table_name, max(end_date)::varchar as end_date
        FROM {db}.coralogix.coralogix_unload_audit
        GROUP BY 1
    """
    with snowflake_connection() as conn:
        res = conn.cursor().execute(sql).fetchall()

    final_dict = {table_name: end_date for table_name, end_date in res}
    return final_dict


def prepare_scripts(**context):
    """
    fetches last updated date from the delta table
    Returns: list with scripts to unload data
    """
    db = os.getenv("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB")
    if Variable.get("is_prod") == "false":
        db = "DEV_" + db
    ti = context["task_instance"]
    audit_dates = ti.xcom_pull(task_ids="get_audit_dates")

    script_list = []
    date = datetime.utcnow().strftime("%Y-%m-%d")
    hour = datetime.utcnow().strftime("%H")
    for table in UNLOAD_TABLES:
        default_start_date = table.get("start_date", "2020-01-01")
        start_date = audit_dates.get(table["table"], default_start_date)
        end_date = get_last_updated_at(
            "snowflake", "account_usage", table["table"], table["date_col"], start_date
        )
        end_date = end_date.strftime("%Y-%m-%d %H:%M:%S.%f")[:-3]
        print("TABLE:", table["table"])
        print("DATES:", start_date, end_date)
        if start_date == end_date:  # No data to unload
            continue
        sql_script = f"""
            COPY INTO @coralogix_s3_stage/{table["table"]}/{date}/{hour}/{table['table']}_{date}_{hour} from (
            SELECT OBJECT_INSERT(
                        OBJECT_INSERT(
                            OBJECT_INSERT(OBJECT_CONSTRUCT(*), 'application', 'snowflake') ,'environment', 'PROD')
                        ,'log_type', '{table["table"]}')
            FROM snowflake.account_usage.{table["table"]}
            WHERE {table["date_col"]} > '{start_date}'
            AND {table["date_col"]} <= '{end_date}'
            );

            INSERT INTO {db}.coralogix.coralogix_unload_audit (
                unloaded_at,
                table_name,
                start_date,
                end_date,
                dag_run_id,
                rows_unloaded
                )
            SELECT current_timestamp(), '{table["table"]}', '{start_date}', '{end_date}', '{ti.run_id}',"rows_unloaded"
            FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
        """
        # TODO: once airflow package issue is sorted remove the replace append([sql_script]) with append(sql_script).
        script_list.append([sql_script])
    return script_list


# TODO: REMOVE THE BELOW METHOD ONCE PACKAGE ISSUE ON AIRFLOW IS FIXED.
def execute_sql_snowflake(query):
    """
    Temp function to execute queries on Snowflake. Replaced SnowflakeOperator due to Airflow package issue.
    The function is hard coded on purpose
    """
    query_list = query.split(";")[0:-1]
    with snowflake_connection() as conn:
        cursor = conn.cursor()
        cursor.execute("USE SCHEMA RAW.API;")
        cursor.execute("USE ROLE LOADER;")
        cursor.execute("USE WAREHOUSE LOADING;")
        cursor.execute(query_list[0])
        res = cursor.execute(query_list[1])
        print(res.fetchall())


with DAG(
    dag_id=get_current_folder_name(),  # send_coralogix_s3
    schedule="5 * * * *",
    default_args=default_args,
    description="Unloads snowflake account usage logs to s3. These will be used by coralogix.",
    tags=["infoSec", "logs", "snowflake", "coralogix", "s3"],
    catchup=False,
) as dag:
    last_dates = PythonOperator(
        task_id="get_audit_dates",
        python_callable=get_audit_dates,
    )

    unload_scripts = PythonOperator(
        task_id="prepare_scripts",
        python_callable=prepare_scripts,
    )

    run_queries = PythonOperator.partial(
        task_id="run_queries",
        python_callable=execute_sql_snowflake,
        sla=None,
    ).expand(op_args=unload_scripts.output)

    # run_queries = SnowflakeOperator.partial(
    #     task_id="run_queries",
    #     snowflake_conn_id="snowflake_load_conn",
    #     database="RAW",
    #     schema="API",
    #     sla=None,
    # ).expand(sql=unload_scripts.output)

    last_dates >> unload_scripts >> run_queries
