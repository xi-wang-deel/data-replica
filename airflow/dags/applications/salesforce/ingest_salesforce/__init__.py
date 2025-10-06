import logging
from datetime import datetime, timedelta

from airflow.decorators import dag, task
from airflow.providers.snowflake.operators.snowflake import SnowflakeOperator
from applications.salesforce.ingest_salesforce.salesforce_config import MODELS_CONFIG
from dag_owners.owners import get_owner
from deel_custom_packages.operators.SnowflakeToSalesforceOperator import (
    SnowflakeToSalesforceOperator,
)
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.slack_utils import slack

log = logging.getLogger("airflow.task")

default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "start_date": datetime(2024, 10, 25),
    "on_failure_callback": slack.send_dag_failure_alert,
    "retries": 0,
    "params": {
        "full_refresh": False,
        "db": "OUTBOUND_INTEGRATIONS",
    },
    "retry_delay": timedelta(minutes=1),
    "concurrency": 1,
}


for model, config in MODELS_CONFIG.items():
    if model != "accounts_organizations_nulls":

        @dag(
            dag_id=get_current_folder_name() + "_" + str(model),  # ingest_salesforce
            schedule_interval=config["schedule_interval"] if is_prod() else None,
            user_defined_macros={
                "is_prod": is_prod,
            },
            description="Send data from Snowflake to Salesforce",
            catchup=False,
            max_active_runs=1,
            concurrency=1,
            tags=["salesforce", "snowflake", model],
            default_args=default_args,
            render_template_as_native_obj=True,
            doc_md="README.md",
        )
        def main():
            @task
            def start_task():
                """
                Dummy task to mark the beginning of the dag
                """
                log.info("starting DAG run...")

            create_schema = SnowflakeOperator(
                task_id="create_schema",
                sql="ddl/create_schema.sql",
                snowflake_conn_id="snowflake_load_conn",
            )

            @task
            def end_task():
                """
                Dummy task to mark the end of the dag
                """
                log.info("DAG run successfully.")

            start_task_obj = start_task()
            end_task_obj = end_task()

            @task(task_id=f"load_salesforce_{model}")
            def load_salesforce(model_var, config_var, **kwargs):
                load_salesforce_task = SnowflakeToSalesforceOperator(
                    task_id=f"load_salesforce_{model_var}",
                    db=kwargs["params"]["db"],
                    model_config=config_var,
                    model_name=model_var,
                    operation=config_var["ingestion_type"],
                    salesforce_object=config_var["salesforce_object"],
                )

                return load_salesforce_task.execute(kwargs)

            if model == "accounts_organizations":
                @task
                def load_salesforce_accounts_organizations_nulls(**kwargs):
                    accounts_organizations_nulls = SnowflakeToSalesforceOperator(
                        task_id="load_salesforce_accounts_organizations_nulls",
                        db=kwargs["params"]["db"],
                        model_config=MODELS_CONFIG["accounts_organizations_nulls"],
                        model_name="accounts_organizations_nulls",
                        operation="upsert",
                        salesforce_object="Account",
                    )

                    return accounts_organizations_nulls.execute(kwargs)

                (
                    start_task_obj
                    >> create_schema
                    >> load_salesforce_accounts_organizations_nulls()
                    >> load_salesforce(model_var=model, config_var=config)
                    >> end_task_obj
                )

            else:
                (
                    start_task_obj
                    >> create_schema
                    >> load_salesforce(model_var=model, config_var=config)
                    >> end_task_obj
                )

        main()
