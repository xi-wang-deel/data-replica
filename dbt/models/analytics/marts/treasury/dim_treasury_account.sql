{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    tfa.financial_account_id,
    tfa.created_at,
    tfa.financial_institution_id,
    tfa.treasury_legal_entity_id,
    tc.code as currency_code,
    tc.name as currency_name,
    tc.type as currency_type,
    tfa.iban,
    tfa.account_use,
    tfa.account_type,
    tfa.swift,
    tfa.account_number,
    tfa.is_active,
    tfa.routing_number,
    tfa.name,
    tfa.opening_date,
    tfa.account_status
from {{ active_snapshot('treasury_financial_accounts_snapshot') }} tfa
    left join {{ active_snapshot('treasury_currencies_snapshot') }} tc
        on tc.currency_id = tfa.currency_id