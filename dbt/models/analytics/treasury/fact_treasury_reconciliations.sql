{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    reconciliation_id,
    external_financial_account_id,
    receiver_id,
    explanation,
    type,
    get(get(attachments,0), 'counterPartyAmount')::float as attachment_counter_party_amount,
    get(get(attachments,0), 'counterPartyCurrency')::string as attachment_counter_party_currency,
    get(get(attachments,0), 'amount')::float as attachment_amount,
    get(get(attachments,0), 'fxRate')::float as attachment_fx_rate,
    get(get(attachments,0), 'currency')::string as attachment_currency,
    is_reconciled,
    deel_platform_id,
    deel_platform_type,
    netsuite_journal_entry_id,

    created_at
from {{ active_snapshot('treasury_reconciliations_snapshot') }}
