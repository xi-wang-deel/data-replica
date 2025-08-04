import os

from dag_owners.owners import get_owner

from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.aws_utils import Secrets

from deel_custom_packages.hooks.processing.enrichment.salesforce_enrichment_hook import (
    SalesforceSnowflakeEnrichmentHook
)


dag_default_args = {
    "owner": get_owner("data_platform"),
    "depends_on_past": False,
    "retries": 0,
}


def snowflake_salesforce_enrichment_hook(**kwargs) -> SalesforceSnowflakeEnrichmentHook:
    """
    This function returns an instance of SalesforceSnowflakeEnrichmentHook
    containing the input parameters according to the current execution environment.
    """

    return SalesforceSnowflakeEnrichmentHook(
        cognism_api_host="https://app.cognism.com",
        cognism_api_token=Secrets.get_secret(secret_id="COGNISM_API_TOKEN", secret_name="deel-data-platform-api"),
        source_snowflake_database=os.environ.get("SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB", "DEV_OUTBOUND_INTEGRATIONS"),
        target_snowflake_database=os.environ.get("SNOWFLAKE_RAW_DB", "DEV_RAW"),
        snowflake_config={
            "snowflake_role": "LOADER" if is_prod() else "DEVELOPER",
            "snowflake_warehouse": "LOADING" if is_prod() else "DEV"
        },
        **kwargs
    )
