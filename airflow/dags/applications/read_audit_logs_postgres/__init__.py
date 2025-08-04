import os
import json
import logging

from datetime import datetime
from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import get_last_updated_at
from deel_custom_packages.utils.aws_utils import S3Interface, prep_copy_file, Secrets
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod


default_args = {
    "owner": get_owner("data_platform"),
    "start_date": datetime(2022, 6, 13),
    "on_failure_callback": slack.send_dag_failure_alert,
}


@dag(
    dag_id=get_current_folder_name(),  # read_audit_logs_postgres
    schedule_interval="@daily" if is_prod() else None,
    default_args=default_args,
    catchup=False,
    description="Load audit logs from Postgres to Snowflake",
    tags=["ingestion", "audit", "logs"],
)
def audit_logs():
    @task
    def get_last_target_date() -> str:
        raw_db = os.getenv("SNOWFLAKE_RAW_DB")
        date = get_last_updated_at(
            database=raw_db,
            schema_name="public",
            table_name="audit_cdc",
            date_col="captured_at",
            default="2021-12-31",
        )

        logging.info(f"Getting audit data from {date}")
        return str(date)

    @task
    def get_audit_data_to_s3(last_destination_date: str) -> str:
        import psycopg2

        file_path = "/tmp/audit.csv"
        raw_db = os.getenv("SNOWFLAKE_RAW_DB")
        audit_credentials = json.loads(
            Secrets.get_secret(secret_id="AUDIT_DB_CREDENTIALS", secret_name="deel-data-platform-snowflake")
        )
        query = f"""
        copy(
            select
                coalesce(new_data::json ->> 'id', old_data::json ->> 'id') as id,
                schema_name,
                table_name,
                url,
                username,
                admin_user,
                old_data::json ->> 'status' as old_status,
                new_data::json ->> 'status' as new_status,
                old_data::json ->> 'country_specific_check_items_done'
                    as old_country_specific_check_items_done,
                new_data::json ->> 'country_specific_check_items_done'
                    as new_country_specific_check_items_done,
                coalesce(new_data::json ->> 'updated_at',
                    new_data::json ->> 'updatedAt') as updated_at,
                timestamp_clk as captured_at
            from public.audit
            where
                timestamp_clk >= '{last_destination_date}'
                and timestamp_clk < current_date
                and schema_name = 'public'
                and table_name in ('contract', 'EORSOW')
                and admin_user is not null
                and (new_data::json ->> 'status' is not null
                or new_data::json ->> 'country_specific_check_items_done' is not null)
                and case when table_name = 'EORSOW' then url like '%sign' else true end
        ) to stdout with csv header;
        """
        conn = psycopg2.connect(**audit_credentials)
        cur = conn.cursor()
        try:
            with open(file_path, "w") as f:
                cur.copy_expert(query, f)
        finally:
            cur.close()
            conn.close()

        s3 = S3Interface()

        # Upload files to S3 and remove them from local storage
        copy_sql = prep_copy_file(
            s3,
            [file_path],
            archive=False,
            wipe_local_files=True
        )

        copy_sql += f"""
            insert into {raw_db}.public.audit_cdc
            select *
            from {raw_db}.api.audit
            where captured_at > '{last_destination_date}'
            order by captured_at;
        """
        return copy_sql

    last_date = get_last_target_date()
    # copy_sql = get_audit_data_to_s3(last_date)

    # SnowflakeOperator(
    #     task_id="load_data", snowflake_conn_id="snowflake_load_conn", sql=copy_sql
    # )
    load_data = SnowflakeOperator(
        task_id="load_data",
        snowflake_conn_id="snowflake_load_conn",
        sql="{{ task_instance.xcom_pull(task_ids='get_audit_data_to_s3') }}",
    )

    get_audit_data_to_s3(last_date) >> load_data


dag = audit_logs()
