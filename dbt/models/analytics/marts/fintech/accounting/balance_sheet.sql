-- balance_sheet

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['hourly']
) }}

with final as (
    select
        unique_key,
        account_number,

        -- Strings
        account_name,
        account_type,
        account_description,
        transaction_subsidiary_name,

        -- Numerics
        je_standard_balance_usd,
        je_reversal_balance_usd,
        fx_reevaluation_standard_balance_usd,
        fx_reevaluation_reversal_balance_usd,
        account_balance_usd,
        -- Booleans

        -- Dates
        balance_date
        -- Timestamps

        -- Semi-structured data

    from {{ ref('int_balance_sheet') }}
)

select *
from final
