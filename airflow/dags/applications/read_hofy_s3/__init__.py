import os
import logging
from datetime import datetime
from deel_custom_packages.utils.slack_utils import slack
from airflow.decorators import dag, task
from deel_custom_packages.utils.os_utils import get_current_folder_name
from deel_custom_packages.utils.snowflake_utils import execute_query
from deel_custom_packages.utils.airflow_utils import is_prod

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

    load_data.expand(table=CONFIG)


main()
