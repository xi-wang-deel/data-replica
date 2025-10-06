from datetime import datetime, timedelta
from airflow import DAG
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.operators.simplesat import SimplesatApiOperator
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.dbt_utils import DBT_CONFIG, dbt_post_execution_callback
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
import os

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2022, 7, 21),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 2,
    "retry_delay": timedelta(minutes=1),
}
role = "LOADER" if is_prod() else "PLATFORM_DEVELOPER"
warehouse = os.getenv("SNOWFLAKE_LOADING_WAREHOUSE", "LOADING")

dedup_query = f"""
use role {role};
use warehouse {warehouse};
create or replace temp table RAW.API.SIMPLESAT_DUPS_TEMP AS
select *
                from RAW.API.SIMPLESAT_API_DATA where ID IN(select ID
from RAW.api.simplesat_api_data
group by ID
having count(1) > 1) QUALIFY ROW_NUMBER() OVER (PARTITION BY id ORDER BY question_modified desc) = 1;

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

dag = DAG(
    dag_id=get_current_folder_name(),  # read_simplesat_api
    schedule_interval="0 */4 * * *" if is_prod() else None,
    tags=["simplesat", "api", "dbt"],
    default_args=default_args,
    description="Fetch simplesat data and create data models",
    max_active_runs=1,
    catchup=False,
)

dbt_build = DbtCoreOperator(
    dag=dag,
    task_id="dbt_build",
    dbt_command=f"dbt --use-experimental-parser build -s tag:simplesat {DBT_CONFIG}",
    on_failure_callback=dbt_post_execution_callback,
    on_success_callback=dbt_post_execution_callback
)

api_task = SimplesatApiOperator(
    task_id="fetch_endpoints", dataset="simplesat_api_data", dag=dag
)

load = SnowflakeOperator(
    task_id="stage_data",
    snowflake_conn_id="snowflake_load_conn",
    sql=f"use role {role}; use warehouse {warehouse};" + "{{ task_instance.xcom_pull(task_ids='fetch_endpoints') }}",
    dag=dag,
)

remove_duplicates = SnowflakeOperator(
    task_id="remove_duplicates",
    snowflake_conn_id="snowflake_load_conn",
    sql=dedup_query,
    dag=dag,
)

api_task >> load >> remove_duplicates >> dbt_build
