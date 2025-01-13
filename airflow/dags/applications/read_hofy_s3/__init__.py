import os
import logging
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.operators.dbt import DbtCoreOperator
from deel_custom_packages.utils.dbt_utils import dbt_post_execution_callback

log = logging.getLogger("airflow.task")

CONFIG = [
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.rpt_revenues",
        "s3_key": "rpt_revenue_export/rpt_revenue_export.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.dim_organizations",
        "s3_key": "dim_organizations/dim_organizations.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_bookings",
        "s3_key": "fct_bookings/fct_bookings.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_contributions_from_equipment",
        "s3_key": "fct_contributions_from_equipment/fct_contributions_from_equipment.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_leads",
        "s3_key": "fct_leads/fct_leads.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_opportunities",
        "s3_key": "fct_opportunities/fct_opportunities.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.rpt_acquisition_performance_by_month",
        "s3_key": "rpt_acquisition_performance_by_month/rpt_acquisition_performance_by_month.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.dim_items",
        "s3_key": "dim_items/dim_items.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.dim_suppliers",
        "s3_key": "dim_suppliers/dim_suppliers.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.dim_variants",
        "s3_key": "dim_variants/dim_variants.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_active_catalogue_by_country_by_day",
        "s3_key": "fct_active_catalogue_by_country_by_day/fct_active_catalogue_by_country_by_day.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_arr_contributions",
        "s3_key": "fct_arr_contributions/fct_arr_contributions.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_assignments",
        "s3_key": "fct_assignments/fct_assignments.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_collection_request_items",
        "s3_key": "fct_collection_request_items/fct_collection_request_items.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_collection_requests",
        "s3_key": "fct_collection_requests/fct_collection_requests.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_collections",
        "s3_key": "fct_collections/fct_collections.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_contract_addons",
        "s3_key": "fct_contract_addons/fct_contract_addons.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_contracts",
        "s3_key": "fct_contracts/fct_contracts.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_contributions_from_services",
        "s3_key": "fct_contributions_from_services/fct_contributions_from_services.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_daily_fixed_assets",
        "s3_key": "fct_daily_fixed_assets/fct_daily_fixed_assets.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_daily_inventory",
        "s3_key": "fct_daily_inventory/fct_daily_inventory.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_deliveries",
        "s3_key": "fct_deliveries/fct_deliveries.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_inspections",
        "s3_key": "fct_inspections/fct_inspections.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_invoice_entries",
        "s3_key": "fct_invoice_entries/fct_invoice_entries.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_invoices",
        "s3_key": "fct_invoices/fct_invoices.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_order_items",
        "s3_key": "fct_order_items/fct_order_items.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_orders",
        "s3_key": "fct_orders/fct_orders.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_product_hardware_policies",
        "s3_key": "fct_product_hardware_policies/fct_product_hardware_policies.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_purchase_contracts",
        "s3_key": "fct_purchase_contracts/fct_purchase_contracts.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_purchase_order_items",
        "s3_key": "fct_purchase_order_items/fct_purchase_order_items.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_purchase_orders",
        "s3_key": "fct_purchase_orders/fct_purchase_orders.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_rental_contracts",
        "s3_key": "fct_rental_contracts/fct_rental_contracts.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_request_items",
        "s3_key": "fct_request_items/fct_request_items.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_requests",
        "s3_key": "fct_requests/fct_requests.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_revenue_records",
        "s3_key": "fct_revenue_records/fct_revenue_records.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_saas_subscriptions",
        "s3_key": "fct_saas_subscriptions/fct_saas_subscriptions.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_shipments",
        "s3_key": "fct_shipments/fct_shipments.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.fct_storage_assignments",
        "s3_key": "fct_storage_assignments/fct_storage_assignments.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.mtr_organization_new_user_equip_rate_per_month",
        "s3_key": (
            "mtr_organization_new_user_equip_rate_per_month/"
            + "mtr_organization_new_user_equip_rate_per_month.json.gz"
        ),
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.mtr_organization_service_uptake_by_month",
        "s3_key": "mtr_organization_service_uptake_by_month/mtr_organization_service_uptake_by_month.json.gz",
    },
    {
        "table_name": f"{os.getenv('SNOWFLAKE_RAW_DB')}.hofy_s3.int_users",
        "s3_key": "int_users/int_users.json.gz",
    },
]


ROLE = "LOADER" if is_prod() else "DEVELOPER"
WAREHOUSE = "LOADING" if is_prod() else "DEV"


@dag(
    dag_id=get_current_folder_name(),  # read_hofy_s3
    schedule="15 6 * * *",
    start_date=datetime(2024, 8, 15),
    on_failure_callback=slack.send_dag_failure_alert,
    max_active_runs=1,
    catchup=False,
    tags=["hofy", "s3", "ingestion"],
)
def main():
    @task
    def load_data(table: str) -> None:
        """
        Loads data from S3 into Snowflake.

        This function creates a temporary stage in Snowflake, creates a table using a template,
        and then copies data from the stage into the table.

        Parameters:
            None

        Returns:
            None
        """
        log.info(f"LOADING TABLE {table['table_name']}")
        db: str = os.getenv("SNOWFLAKE_RAW_DB")
        file_format = f"{db}.api.JSON_FORMAT_STRIP_ARRAY"
        stage_name = f"{db}.api.s3_import_hofy_tmp"
        create_stage: str = f"""
            CREATE OR REPLACE temp STAGE {stage_name}
            URL='s3://deel-data-import/hofy/'
            STORAGE_INTEGRATION = S3_DEEL_DATA_INTEG
            file_format = {file_format};
        """

        # Create table using template
        create_table: str = f"""
            CREATE OR REPLACE TABLE {table['table_name']}
            USING TEMPLATE (
                SELECT ARRAY_AGG(object_construct(*))
                FROM TABLE(
                    INFER_SCHEMA(
                    LOCATION=>'@{stage_name}/{table['s3_key']}',
                    FILE_FORMAT=>'{file_format}'
                    )
                ));
        """

        # Copy data from stage into table
        copy_into = f"""
            copy into {table['table_name']}
            from @{stage_name}/{table['s3_key']}
            file_format= {file_format}
            MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;
        """
        execute_query(
            [create_stage, create_table, copy_into],
            returns_results=False,
            role=ROLE,
            warehouse=WAREHOUSE,
        )

    dbt_build = DbtCoreOperator(
        task_id="dbt_build",
        dbt_command="dbt --use-experimental-parser build -s tag:hofy",
        on_failure_callback=dbt_post_execution_callback,
        on_success_callback=dbt_post_execution_callback,
    )
    load_data.expand(table=CONFIG) >> dbt_build


main()
