{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    external_financial_account_id,
    external_legal_entity_id,
    iban,
    name,
    swift,
    account_number,
    metadata,

    created_at,
    updated_at
from {{ active_snapshot('treasury_external_financial_accounts_snapshot') }}
