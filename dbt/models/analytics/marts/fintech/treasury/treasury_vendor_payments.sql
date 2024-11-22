-- treasury_vendor_payments

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select
        --IDs
        unique_key,
        vendor_payment_id,
        vendor_bill_id,
        vendor_credit_id,
        netsuite_id,
        vendor_id,
        creator_id,
        authorizer_id,
        financial_transaction_id,
        debtor_financial_account_id,
        beneficiary_vendor_bank_account_id,
        ap_mapping_id,
        deel_legal_entity_id,
        -- Strings
        memo,
        currency,
        status,
        payment_type,
        creator_type,
        result,
        operation_result,
        deny_reason,
        client_ref,
        -- Numerics
        exchange_rate,
        bill_amount_total_lc,
        bill_amount_total_usd,
        credit_amount_total_lc,
        credit_amount_total_usd,
        credit_amount_unapplied_total_lc,
        credit_amount_unapplied_total_usd,
        amount_total_from_bills_lc,
        amount_total_from_bills_usd,
        amount_total_from_credits_lc,
        amount_total_from_credits_usd,
        -- Booleans
        -- Dates
        authorized_at,
        -- Timestamps
        created_at,
        updated_at,
        first_failed_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ ref('int_vendor_payments') }}
)

select *
from final
