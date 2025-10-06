"""
Fivetran sync tables

This dag is an adhoc dag that syncs tables from deel prod into fivetran. It takes the followong steps.
- Gets the table to be synced from the params. The params allow for up to 5 tables to be synced at a go. Each table must
have a schema_x_name and table_x_name, otherwise we will ignore it.
- Refreshes the fivetran current schema. This allows us to get the current state of the schema and tell if a table has
already been syned or not. Even if a table is not published,it is visible here. Returns a list of tables to be synced
- Update publication. We run queries to update the publication with the tables to sync
- Populate request body. This steps constructs the json to be used to make a PATCH request and update the schema.
- Update fivetran schema. We update the fivetran schema with the request body.
- Refresh fivetran schema. We refresh the schema again to and confirm the tables were synced successfully
- Update logs. We update the table_ingestion_log table with the operation we just did
- Send slack alert to the data-fivetran-requests channel for visibility
- End task
"""
from datetime import datetime, timedelta, timezone
from airflow import AirflowException
from airflow.decorators import dag, task
from dag_owners.owners import get_owner
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.operators.fivetran_connectors import FivetranApiOperator
from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.table_ingestion_log_utils import insert_table_ingestion_logs
from deel_custom_packages.utils.postgres_utils import execute_sql
import logging
from typing import List, Dict

params = {"owner_email": None}
for i in range(1, 6):
    params[f"schema_{i}_name"] = None
    params[f"table_{i}_name"] = None

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 3, 1),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 1,
    "retry_delay": timedelta(minutes=1),
    "params": params
}


@dag(
    dag_id=get_current_folder_name(),  # fivetran_sync_tables
    schedule_interval=None,
    tags=["fivetran"],
    default_args=default_args,
    description="Update publication with table and sync in fivetran",
    max_active_runs=1,
    dagrun_timeout=timedelta(minutes=60),
    catchup=False,
    on_failure_callback=slack.send_task_failure_alert,
    doc_md=__doc__,
)
def taskflow():
    @task
    def start_task():
        """
        Dummy task to mark the beginning of the dag
        """
        logging.info(f"Preparing to sync the tables: {syncing_tables}")

    @task
    def get_params(**kwargs):
        syncing_tables = []
        for i in range(1, 6):
            if kwargs["params"][f"schema_{i}_name"] and kwargs["params"][f"table_{i}_name"]:
                syncing_tables.append(
                    {
                        "schema_name": kwargs["params"][f"schema_{i}_name"],
                        "table_name": kwargs["params"][f"table_{i}_name"],
                        "owner": kwargs["params"]["owner_email"],
                    }
                )
        return syncing_tables

    syncing_tables = get_params()

    @task
    def check_table_status(syncing_tables: List[Dict], fivetran_schema: dict, stage: str) -> List[Dict]:
        """
        Checks if tables to be synced exists and if they are enabled in Fivetran
        """
        logging.info("getting the current status of tables to sync in fivetran")
        missing_tables = []
        already_synced_tables = []
        tables_to_sync = []
        for table in syncing_tables:
            schema_name = table["schema_name"]
            table_name = table["table_name"]
            enabled_status = fivetran_schema.get(
                "data", {}).get(
                    "schemas", {}).get(
                        schema_name, {}).get(
                            "tables", {}).get(
                                table_name, {}).get(
                                    "enabled"
                                    )
            if enabled_status is None:
                missing_tables.append(table)
            elif enabled_status:
                already_synced_tables.append(table)
            elif not enabled_status:
                tables_to_sync.append(table)

        if missing_tables:
            raise AirflowException(f'The following tables do not exist: {missing_tables}')

        if already_synced_tables:
            logging.info(f"the following tables are already synced and will be ignored: {already_synced_tables}")

        if tables_to_sync:
            logging.info(f"The following tables will be synced: {tables_to_sync}")

        if stage == "initial" and not tables_to_sync:
            raise AirflowException('All the given tables found in synced in Fivetran')
        elif stage == "initial":
            return tables_to_sync
        elif stage == "final" and tables_to_sync:
            # if tables were successfully synced this should return null
            raise AirflowException('Tables were not properly synced')
        elif stage == "final":
            logging.info("tables were successfully synced")
            # returning the tables that have been synced to be used to load logs
            return already_synced_tables
        else:
            raise ValueError("unknown stage")

    reload_schema = FivetranApiOperator(
        task_id="reload_schema",
        group_id="tobacco_pharynx",
        method="reload_schema",
        connector_id="palm_continually",
    )

    rerun_reload_schema = FivetranApiOperator(
        task_id="rerun_reload_schema",
        group_id="tobacco_pharynx",
        method="reload_schema",
        connector_id="palm_continually",
    )

    @task
    def update_publication(table_list: List[Dict]):
        """
        Update the publication in prod DB by running a stored procedure
        """
        queries = [
            f"""
            select dbutils.add_table_to_publication('{t["schema_name"]}','{t["table_name"]}','fivetran_pub')
            """
            for t in table_list
        ]
        execute_sql(queries)

    @task
    def populate_request_body(tables):
        """
        Populate request body and return a json to be used to make an API request
        """
        request_body = {'schemas': {}}
        for table in tables:
            schema_name = table['schema_name']
            table_name = table['table_name']

            if schema_name not in request_body['schemas']:
                request_body['schemas'][schema_name] = {'enabled': True, 'tables': {}}

            request_body['schemas'][schema_name]['tables'][table_name] = {'enabled': True}

        return request_body

    tables_to_sync = check_table_status(
        syncing_tables=syncing_tables,
        fivetran_schema=reload_schema.output,
        stage="initial",
    )

    t_update_publication = update_publication(tables_to_sync)
    t_populate_request_body = populate_request_body(tables_to_sync)

    update_fivetran_schema = FivetranApiOperator(
        task_id="update_fivetran_schema",
        group_id="tobacco_pharynx",
        method="sync_tables",
        connector_id="palm_continually",
        request_body_task="populate_request_body",
    )

    synced_tables = check_table_status(
        syncing_tables=tables_to_sync,
        fivetran_schema=rerun_reload_schema.output,
        stage="final",
    )

    @task
    def update_logs(table_list: List[Dict]):
        """
        update logs table
        """
        time_utc = datetime.now(timezone.utc)

        values = [
            ("PUBLISH_AND_SYNC", "deel", t['schema_name'], t['table_name'], t['owner'], time_utc) for t in table_list
        ]
        insert_table_ingestion_logs(values=values)

    t_update_logs = update_logs(synced_tables)

    @task
    def send_slack_alert(table_list: List[Dict], **kwargs):
        """
        Sends a slack message confirming the deletion from publication or the two are in sync.
        """
        message = """
        The following tables have been synced. They will be in `RAW` DB after the next fivetran sync (in up to 2 hours)
        ```"""
        for table in table_list:
            message += f"    - deel_{table['schema_name']}.{table['table_name']}\n"
        message += "```"

        slack.send_message(message=message, channel="C06GKLXB4N8", context=kwargs)

    t_send_slack_alert = send_slack_alert(synced_tables)

    @task
    def end_task():
        """
        Dummy task to mark the end of the dag
        """
        print("ending task")

    (
        start_task()
        >> syncing_tables
        >> reload_schema
        >> tables_to_sync
        >> t_update_publication
        >> t_populate_request_body
        >> update_fivetran_schema
        >> rerun_reload_schema
        >> synced_tables
        >> [t_update_logs, t_send_slack_alert]
        >> end_task()
    )


taskflow()
