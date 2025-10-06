from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from maintenance.tmp_convert_transient_tables.transient_utils import (
    get_manifest,
    # get_all_snapshot_and_incremental_models,
    get_incremental_models_by_type,
    convert_transient_tables,
    get_current_table_details,
    load_audit,
    create_audit_table,
)
import logging as log

log.getLogger("airflow.task")


@dag(
    dag_id=get_current_folder_name(),
    schedule=None,
    start_date=datetime(2024, 7, 29),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
)
def main():
    @task
    def _create_audit_table():
        create_audit_table()

    @task(multiple_outputs=True)
    def _get_all_tables():
        """returns a dict with all tables and thei current state"""
        manifest = get_manifest()
        log.info("Parsing the manifest...")
        incremental_models = get_incremental_models_by_type(manifest, "incremental")
        log.info("ALL INCREMENTAL MODELS PATHS!!")
        for model in incremental_models.values():
            print(model["model_path"] + ",")
        snapshot_models = get_incremental_models_by_type(manifest, "snapshot")
        print("Incremental", len(list(incremental_models.keys())))
        print("Snapshots", len(list(snapshot_models.keys())))
        return {
            "snapshot": get_current_table_details(snapshot_models),
            "incremental": get_current_table_details(incremental_models),
        }

    @task
    def _convert_transient_tables(tables):
        tables = convert_transient_tables(tables)
        return tables

    @task
    def _load_audit(tables):
        """Gets the current state after the conversion for auditing purposes"""
        tables = get_current_table_details(tables, "after")
        load_audit(tables)

    all_tables = _get_all_tables()
    print(all_tables)
    convert_incremental = _convert_transient_tables(all_tables["incremental"])
    convert_snapshots = _convert_transient_tables(all_tables["snapshot"])
    # converted_tables = _convert_transient_tables(all_tables)
    _create_audit_table() >> all_tables >> [convert_snapshots, convert_incremental]
    _load_audit(convert_snapshots)
    _load_audit(convert_incremental)


main()
