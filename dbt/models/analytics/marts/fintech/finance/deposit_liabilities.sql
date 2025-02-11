-- deposit_liabilities

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        deposits_liability_key,
        contract_id,
        contract_oid,
        invoice_id,
        parent_invoice_id,
        organization_id,
        legal_entity_id,
        -- Strings
        organization_name,
        legal_entity_name,
        contract_name,
        contract_status,
        type,
        status,
        parent_invoice_status,
        payment_currency,
        deposit_currency,
        transaction_type,
        deposit_type,

        -- Numerics
        payment_amount,
        amount,
        invoice_amount_usd,
        invoice_amount_usd_todays_fx_rate,
        todays_fx_rate,
        invoice_amount_usd_fx_2023_12,
        invoice_amount_usd_fx_2024_03,
        invoice_amount_usd_fx_2024_06,
        invoice_amount_usd_fx_2024_09,
        invoice_amount_usd_fx_2024_12,
        -- Booleans
        is_contract_refunded_off_platform,
        is_money_received_at_missing,

        -- Dates
        transacted_date,
        refund_for_contract_termination_from_date
        -- Timestamps

    from {{ ref('int_deposit_liabilities') }}
)

select *
from final
