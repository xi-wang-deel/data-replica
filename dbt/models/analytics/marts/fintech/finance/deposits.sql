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
        refund_for_invoice_id,
        organization_id,
        recipient_legal_entity_id,
        -- Strings
        type,
        organization_name,
        recipient_legal_entity_name,
        contract_aggregation,
        data_source,
        data_description,
        transaction_type,
        deposit_type,
        currency,
        payment_currency,
        status,
        refund_source_deposit_status,
        contract_name,
        contract_status,
        -- Numerics
        amount,
        amount_usd,
        -- Booleans
        is_refunded_off_platform,
        is_from_client_balance,
        is_matching_type,
        -- Dates
        refund_for_contract_termination_from_date,
        -- Timestamps
        issued_at,
        paid_at,
        accounting_transaction_at
        -- Semi-structured data
    from {{ ref('int_deposits') }}
)

select *
from final
