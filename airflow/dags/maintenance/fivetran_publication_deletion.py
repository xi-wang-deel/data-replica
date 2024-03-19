from datetime import datetime, timedelta, timezone
from airflow import DAG
from airflow.operators.dummy import DummyOperator
from airflow.operators.python import PythonOperator
from airflow.operators.python_operator import BranchPythonOperator
from deel_custom_packages.operators.fivetran_connectors import FivetranApiOperator
from deel_custom_packages.utils.slack_utils import (
    slack_alert,
    send_task_failure_alert,
    send_slack_message_api
)
from deel_custom_packages.utils.snowflake_utils import create_table, bulk_insert
from deel_custom_packages.utils.postgres_utils import execute_sql
import logging
import os
import pandas as pd

default_args = {
    "owner": "Martin",
    "depends_on_past": False,
    "start_date": datetime(2024, 3, 1),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

dag = DAG(
    dag_id="fivetran_publication_deletion",
    schedule_interval="0 3 * * 7",
    tags=["fivetran"],
    default_args=default_args,
    description="Delete ununsed tables from fivetran publication",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
    on_failure_callback=send_task_failure_alert,
)
get_publication_query = """
    select
        publication_name,
        schema_name,
        table_name
    from dbutils.publication_tables_configuration_vw
    where publication_name in ('fivetran_pub')
"""


def get_schema_name(**kwargs):
    """
    Gets the actual schema name and return a df with schema name and table name
    """
    ti = kwargs["ti"]
    tables = ti.xcom_pull(task_ids="get_fivetran_synced_tables")
    schemas = ti.xcom_pull(task_ids="get_fivetran_synced_schemas")

    data = []
    for table in tables:
        schema_name = next(schema["name_in_source"] for schema in schemas if schema["id"] == table["parent_id"])
        data.append({"schema_name": schema_name, "table_name": table["name_in_source"]})
    df = pd.DataFrame(data)
    return df


def compare_df(**kwargs):
    """
    compares publication vs fivetran
    """
    ti = kwargs["ti"]
    pub = ti.xcom_pull(task_ids="get_current_publication")
    five = ti.xcom_pull(task_ids="get_current_fivetran_sync")

    # left join to find tables in publication not in fivetran
    pub_not_in_five = pub.merge(five, on=["schema_name", "table_name"], how="left", indicator=True)
    pub_not_in_five = pub_not_in_five[pub_not_in_five["_merge"] == "left_only"].drop(columns="_merge")
    pub_not_in_five["not_in"] = "fivetran"

    # find tables in fivetran and not in publication
    five_not_in_pub = five.merge(pub, on=["schema_name", "table_name"], how="left", indicator=True)
    five_not_in_pub = five_not_in_pub[five_not_in_pub["_merge"] == "left_only"].drop(columns="_merge")
    five_not_in_pub["not_in"] = "publication"

    # check if publication needs to be updated
    update_pub = len(pub_not_in_five) != 0
    ti.xcom_push(key='update_pub', value=update_pub)

    # Concatenate the results
    result_df = pd.concat([pub_not_in_five, five_not_in_pub], ignore_index=True)

    logging.info(f"These are the mismatches: {result_df.to_dict(orient='records')}")

    return result_df


def branch_function(**kwargs):
    ti = kwargs["ti"]
    update_pub = ti.xcom_pull(task_ids="compare_publication_and_fivetran", key="update_pub")
    if update_pub:
        return "update_publication"
    else:
        return "skip_publication_update"


def update_publication_func(**kwargs):
    """
    Remove tables from fivetran publication
    """
    ti = kwargs["ti"]
    table_diff = ti.xcom_pull(task_ids="compare_publication_and_fivetran")
    drop_list = table_diff[table_diff["not_in"] == "fivetran"].to_dict(orient="records")
    if drop_list:
        logging.info("Found tables to remove from publication")
        remove_from_pub_queries = [
            f"""
            select dbutils.remove_table_from_publication('{t["schema_name"]}','{t["table_name"]}','fivetran_pub')
            """
            for t in drop_list
        ]
        execute_sql(remove_from_pub_queries)
        ti.xcom_push(key='drop_list', value=drop_list)
    else:
        logging.info("Publication is up to date. Exiting...")


def update_log_table(**kwargs):
    """
    Create logs table and update it with the changes done
    """
    ti = kwargs["ti"]
    drop_list = ti.xcom_pull(task_ids="update_publication", key="drop_list")
    time_utc = datetime.now(timezone.utc)

    values = [
        ("REMOVE_FROM_PUBLICATION", "deel", d['schema_name'], d['table_name'], "AIRFLOW", time_utc) for d in drop_list
    ]
    raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")
    schema = "data_observability"
    table_name = "table_ingestion_log"
    table_ingestion_log_cols = {
        "id": "INTEGER IDENTITY PRIMARY KEY",
        "operation": "VARCHAR",
        "table_source": "VARCHAR",
        "schema_name": "VARCHAR",
        "table_name": "VARCHAR",
        "created_by": "VARCHAR",
        "created_at": "TIMESTAMP_TZ",
    }
    create_table(
        db=raw_db,
        schema=schema,
        table_name=table_name,
        cols_dict=table_ingestion_log_cols
    )
    columns = ', '.join([col for col in table_ingestion_log_cols.keys() if col != "id"])
    placeholders = ', '.join(['%s'] * (len(table_ingestion_log_cols)-1))

    sql = f"""
        INSERT INTO {raw_db}.{schema}.{table_name} ({columns})
        VALUES ({placeholders})
    """
    print(sql)
    bulk_insert(sql=sql, values=values)


def send_slack_alert(**kwargs):
    """
    Sends a slack message confirming the deletion from publication or the two are in sync.
    """
    ti = kwargs["ti"]
    update_pub = ti.xcom_pull(task_ids="compare_publication_and_fivetran", key="update_pub")
    if update_pub:
        results = ti.xcom_pull(task_ids="update_publication", key="drop_list")
        message = "The following tables have been removed from the publication since they were not synced in fivetran."
        for table in results:
            message += f"\n    - deel_{table['schema_name']}.{table['table_name']}"
    else:
        message = "Fivetran and postgres publication are in sync."

    send_slack_message_api(message=message, channel="C06GKLXB4N8", context=kwargs)


start_task = DummyOperator(task_id="start_task", dag=dag)

get_current_publication = PythonOperator(
    dag=dag,
    task_id="get_current_publication",
    python_callable=execute_sql,
    provide_context=True,
    op_kwargs={"query": get_publication_query, "has_results": True}
)

get_fivetran_synced_schemas = FivetranApiOperator(
    dag=dag,
    task_id="get_fivetran_synced_schemas",
    group_id="tobacco_pharynx",
    method="get_schemas",
    connector_id="palm_continually",
)

get_fivetran_synced_tables = FivetranApiOperator(
    dag=dag,
    task_id="get_fivetran_synced_tables",
    group_id="tobacco_pharynx",
    method="get_tables",
    connector_id="palm_continually",
)

get_current_fivetran_sync = PythonOperator(
    dag=dag,
    task_id="get_current_fivetran_sync",
    provide_context=True,
    python_callable=get_schema_name,
)

compare_publication_and_fivetran = PythonOperator(
    dag=dag,
    task_id="compare_publication_and_fivetran",
    provide_context=True,
    python_callable=compare_df,
)

check_for_pub_updates = BranchPythonOperator(
    dag=dag,
    task_id='check_for_pub_updates',
    python_callable=branch_function,
    provide_context=True,
)

update_publication = PythonOperator(
    dag=dag,
    task_id="update_publication",
    provide_context=True,
    python_callable=update_publication_func,
)

update_logs = PythonOperator(
    dag=dag,
    task_id="update_logs",
    provide_context=True,
    python_callable=update_log_table,
)

send_alert = PythonOperator(
    dag=dag,
    task_id="send_alert",
    provide_context=True,
    python_callable=send_slack_alert,
    trigger_rule="one_success",
)
skip_publication_update = DummyOperator(task_id="skip_publication_update", dag=dag)
end_task = DummyOperator(task_id="end_task", dag=dag)

start_task >> [
    get_fivetran_synced_schemas, get_fivetran_synced_tables
    ] >> get_current_fivetran_sync >> compare_publication_and_fivetran >> check_for_pub_updates
start_task >> get_current_publication >> compare_publication_and_fivetran >> check_for_pub_updates
check_for_pub_updates >> [update_publication, skip_publication_update]
update_publication >> update_logs >> send_alert >> end_task
skip_publication_update >> send_alert >> end_task
