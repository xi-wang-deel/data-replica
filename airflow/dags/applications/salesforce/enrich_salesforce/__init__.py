"""
This DAG orchestrates the Salesforce Data Enrichment Workflows
using the Cognism API to enrich data and storing it back to
Snowflake.
"""

import logging

from datetime import datetime

from airflow.decorators import dag, task

from applications.salesforce.enrich_salesforce.config import dag_default_args
from applications.salesforce.enrich_salesforce.config import snowflake_salesforce_enrichment_hook

from deel_custom_packages.utils.slack_utils import slack
from deel_custom_packages.utils.airflow_utils import is_prod
from deel_custom_packages.utils.os_utils import get_current_folder_name


@dag(
    dag_id=get_current_folder_name(),  # enrich_salesforce
    default_args=dag_default_args,
    max_active_runs=1,
    start_date=datetime(2025, 4, 10),
    tags=["enrichment", "salesforce"],
    schedule_interval="0 8 * * *" if is_prod() else None,
    on_failure_callback=slack.send_dag_failure_alert,
    catchup=False,
    doc_md=__doc__
)
def main():

    @task
    def start():
        logging.info("Starting Salesforce Data Enrichment Workflow")

    @task
    def enrich_salesforce_accounts(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.enrich_cognism_salesforce_accounts()

    @task
    def persist_enriched_salesforce_accounts(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.persist_cognism_enriched_accounts()

    @task
    def enrich_salesforce_contacts(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.enrich_cognism_salesforce_contacts()

    @task
    def persist_enriched_salesforce_contacts(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.persist_cognism_enriched_contacts()

    @task
    def enrich_cognism_salesforce_accounts_by_country(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.enrich_cognism_salesforce_accounts_by_country()

    @task
    def persist_cognism_salesforce_accounts_by_country(**kwargs):
        cognism_api_hook = snowflake_salesforce_enrichment_hook(**kwargs)
        cognism_api_hook.persist_cognism_search_contacts()

    @task
    def end():
        logging.info("Finishing Salesforce Data Enrichment Workflow")

    _enrich_salesforce_accounts = enrich_salesforce_accounts()
    _enrich_salsforce_contacts = enrich_salesforce_contacts()

    _persist_enriched_salesforce_accounts = persist_enriched_salesforce_accounts()
    _persist_enriched_salesforce_contacts = persist_enriched_salesforce_contacts()

    _enrich_cognism_salesforce_accounts_by_country = enrich_cognism_salesforce_accounts_by_country()
    _persist_cognism_salesforce_accounts_by_country = persist_cognism_salesforce_accounts_by_country()

    _end = end()

    (
        start() >> [
            _enrich_salesforce_accounts,
            _enrich_salsforce_contacts,
            _enrich_cognism_salesforce_accounts_by_country
        ]
    )

    _enrich_salesforce_accounts >> _persist_enriched_salesforce_accounts >> _end
    _enrich_salsforce_contacts >> _persist_enriched_salesforce_contacts >> _end
    _enrich_cognism_salesforce_accounts_by_country >> _persist_cognism_salesforce_accounts_by_country >> _end


main()
