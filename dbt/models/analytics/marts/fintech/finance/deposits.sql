-- deposits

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
        unique_key,
        invoice_id,
        contract_id,
        parent_invoice_id,
        organization_id,
        recipient_legal_entity_id,
        -- Strings
        type,
        data_source,
        transaction_type,
        deposit_type,
        currency,
        payment_currency,
        status,
        contract_status,
        -- Numerics
        amount,
        amount_usd,
        -- Booleans
        is_refunded_off_platform,
        -- Dates
        -- Timestamps
        issued_at
        -- Semi-structured data
    from {{ ref('int_deposits') }}
)

select *
from final
