-- dim_treasury_account

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
) }}

with final as (
    select
    -- IDs
        financial_account_id,
        financial_institution_id,
        treasury_legal_entity_id,
        netsuite_account_id,
        master_financial_account_id,
        iban,
        swift,
        account_number,
        routing_number,
        -- Strings
        currency_code,
        currency_name,
        currency_type,
        account_use,
        account_type,
        account_status,
        name,
        account_deel_group,
        -- Numerics
        total_transactions,
        total_transactions_before_opening_date,
        total_transactions_after_closing_date,
        -- Booleans
        is_active,
        is_subledger_account,
        -- Dates
        opening_date,
        closing_date,
        -- Timestamps
        created_at
    -- Semi-structured data

    from {{ ref('int_treasury_account') }}
)

select *
from final
