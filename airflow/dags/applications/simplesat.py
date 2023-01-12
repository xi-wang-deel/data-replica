from datetime import datetime, timedelta
import os
from airflow.models import Variable
from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator

from snowflake_utils import snowflake_connection
from simplesat import SimplesatApiOperator
from slack_utils import slack_alert
from dbt_utils import DBT_CONFIG


default_args = {
    "depends_on_past": False,
    "start_date": datetime(2022, 7, 21),
    "on_failure_callback": slack_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
}

SIMPLESET_WORKERS = int(Variable.get("SIMPLESET_WORKERS", "5"))
raw_db = os.getenv("SNOWFLAKE_RAW_DB", "RAW")


def stage_data(task_name, ti):
    sql_query = ti.xcom_pull(task_ids=task_name, key="return_value")
    sql_queries = sql_query.split(";")
    with snowflake_connection() as con:
        for q in sql_queries:
            con.cursor().execute(q)


def remove_duplicates():
    sql_query = """
    create or replace temp table RAW.API.SIMPLESAT_DUPS_TEMP AS
    select distinct *
                    from RAW.API.SIMPLESAT_API_DATA where ID IN(select ID
    from RAW.api.simplesat_api_data
    group by ID
    having count(1) > 1);

    delete
    from RAW.API.SIMPLESAT_API_DATA
    where id in (select id from RAW.API.SIMPLESAT_DUPS_TEMP);

    insert into RAW.API.SIMPLESAT_API_DATA
    select * from RAW.API.SIMPLESAT_DUPS_TEMP;

    create or replace temp table RAW.API.SIMPLESAT_DUPS_TEMP AS
    select max(id) as id, concat(question_id,ticket_external_id) as concat_key
                    from RAW.API.SIMPLESAT_API_DATA A
                    where concat(question_id,ticket_external_id)
                        IN(select concat(question_id,ticket_external_id)
    from RAW.api.simplesat_api_data B
    where ticket_external_id <> ''
    group by ticket_external_id,question_id
    having count(1) > 1)
    group by ticket_external_id,question_id;

    delete from RAW.API.SIMPLESAT_API_DATA A
    where exists  (select concat(question_id,ticket_external_id)
                   from RAW.API.SIMPLESAT_DUPS_TEMP B
                   where concat(A.question_id,A.ticket_external_id) = B.concat_key
                     and A.id <> B.id  )
    """
    sql_queries = sql_query.split(";")
    with snowflake_connection() as con:
        for q in sql_queries:
            con.cursor().execute(q)


dag = DAG(
    dag_id="read_simplesat_api",
    schedule_interval="0 */6 * * *",
    tags=["simplesat", "api", "dbt"],
    default_args=default_args,
    description="Fetch simplesat data and create data models",
    max_active_runs=1,
    catchup=False,
)
truncate_raw = SnowflakeOperator(
    task_id="truncate_raw",
    snowflake_conn_id="snowflake_load_conn",
    sql=f"truncate {raw_db}.API.SIMPLESAT_API_DATA",
    dag=dag,
)

dbt_build = BashOperator(
    dag=dag,
    task_id="dbt_build",
    bash_command=f"dbt --use-experimental-parser "
    f"--no-write-json build -s tag:simplesat {DBT_CONFIG}",
)

remove_dups = PythonOperator(
    task_id="remove_dups", dag=dag, python_callable=remove_duplicates
)

for i in range(1, SIMPLESET_WORKERS + 1):
    # t_num = i if i == 1 else i - 1
    task_name = "fetch_endpoints_" + str(i)
    api_task = SimplesatApiOperator(task_id=task_name, task_num=i, dag=dag)

    stage_task = PythonOperator(
        task_id="stage_data_" + str(i),
        dag=dag,
        python_callable=stage_data,
        op_kwargs={"task_name": task_name},
    )
    truncate_raw >> api_task >> stage_task >> remove_dups

remove_dups >> dbt_build
