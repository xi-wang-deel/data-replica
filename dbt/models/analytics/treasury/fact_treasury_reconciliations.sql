{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "transform"]
) }}

select 
    reconciliation_id,
    external_financial_account_id,
    receiver_id,
    explanation,
    type,
    attachments,
    is_reconciled,
    deel_platform_id,
    deel_platform_type,

    created_at
from {{ active_snapshot('treasury_reconciliations_snapshot') }}
