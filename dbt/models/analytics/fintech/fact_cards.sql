{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select 
    card_transaction_id, 
    card_id,
    contractor_id,
    created_at,
    updated_at,
    transaction_at,
    transaction_currency,
    transaction_amount, 
    account_currency,
    account_amount,
    type, 
    status,
    replace(lower(decline_reason), '.', '') as decline_reason,
    auth_code,
    merchant_country,
    merchant_city,
    merchant_id,
    merchant_name,
    transaction_type,
    acquirer_country_code,
    mcc,
    combined_description,
    irs_description,
    is_irs_reportable
from {{ active_snapshot('card_transactions_snapshot') }}
