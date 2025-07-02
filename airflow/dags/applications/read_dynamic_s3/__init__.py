from datetime import timedelta
from airflow.decorators import dag, task
from airflow.utils.dag_parsing_context import get_parsing_context
from applications.read_dynamic_s3.utils import (
    default_args,
    create_stage,
    create_table_from_file,
    drop_table,
    load_from_stage,
    merge_data,
    get_folder_name,
    )
from deel_custom_packages.utils.airflow_utils import log, is_prod
import os
import yaml


dag_prefix = "read"
dag_suffix = "s3"
current_dir = os.path.dirname(os.path.abspath(__file__))
abs_config_path = os.path.join(current_dir, "config.yaml")
current_dag_id = get_parsing_context().dag_id

with open(abs_config_path, "r") as file:
    s3_configs = yaml.safe_load(file)

for s3_config in s3_configs:
    name = s3_config["name"]
    schedule_interval = s3_config["schedule_interval"]
    dag_id = f"{dag_prefix}_{name}_{dag_suffix}"
    if current_dag_id is not None and current_dag_id not in (dag_id, "airflow_cleanup"):
        continue

    @dag(
        dag_id=dag_id,
        schedule_interval=schedule_interval if is_prod() else None,
        tags=["s3", "dynamic_s3", "ingestion"],
        default_args=default_args,
        description="Ingest S3 files to Snowflake",
        max_active_runs=1,
        dagrun_timeout=timedelta(minutes=60),
        catchup=False,
        doc_md=__doc__,
    )
    def main():
        @task
        def start_task():
            """
            Dummy task to mark the beginning of the dag
            """
            log.info("starting task")

        @task
        def create_stage_task(s3_url: str, stage_name: str):
            create_stage(s3_url=s3_url, stage_name=stage_name)

        @task
        def create_main_table(table_name: str, stage_name: str, folder_path: str = None):
            create_table_from_file(
                table_name=table_name, stage_name=stage_name, folder_path=folder_path, is_delta=False
            )

        @task
        def create_delta_table(table_name: str, stage_name: str, folder_path: str = None):
            create_table_from_file(
                table_name=table_name, stage_name=stage_name, folder_path=folder_path, is_delta=True
            )

        @task
        def load_delta(table_name: str, stage_name: str, folder_path: str = None, file_pattern: str = None):
            load_from_stage(
                table_name=table_name, stage_name=stage_name, folder_path=folder_path, file_pattern=file_pattern
            )

        @task
        def merge_delta_data(table_name: str):
            merge_data(table_name=table_name)

        @task
        def drop_delta_table(table_name: str, is_delta: bool = True):
            drop_table(table_name=table_name, is_delta=is_delta)

        @task
        def end_task():
            """
            Dummy task to mark the end of the dag
            """
            log.info("ending task successfully")

        folder_path = get_folder_name(**s3_config)

        t_start_task = start_task()
        t_create_stage = create_stage_task(
            s3_url=f"s3://{s3_config['s3_bucket']}/{s3_config['file_path']}",
            stage_name=s3_config["stage_name"],
        )
        t_create_table = create_main_table(
            table_name=s3_config["name"],
            stage_name=s3_config["stage_name"],
            folder_path=folder_path,
        )
        t_create_delta_table = create_delta_table(
            table_name=s3_config["name"],
            stage_name=s3_config["stage_name"],
            folder_path=folder_path,
        )
        t_load_delta = load_delta(
            table_name=s3_config["name"],
            stage_name=s3_config["stage_name"],
            folder_path=folder_path,
            file_pattern=s3_config["file_pattern"],
        )
        t_merge_delta_data = merge_delta_data(table_name=s3_config["name"])
        t_drop_delta_table = drop_delta_table(table_name=s3_config["name"])
        t_end_task = end_task()

        (
            t_start_task
            >> t_create_stage
            >> [t_create_table, t_create_delta_table]
            >> t_load_delta
            >> t_merge_delta_data
            >> t_drop_delta_table
            >> t_end_task
        )

main()
