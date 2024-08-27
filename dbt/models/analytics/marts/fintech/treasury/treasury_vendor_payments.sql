-- treasury_vendor_payments

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'vendor_payment_id',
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
        bill_amount_total,
        credit_amount_total,
        credit_amount_unapplied_total,
        status,
        payment_type,
        creator_type,
        result,
        operation_result,
        deny_reason,
        client_ref,
        -- Numerics
        exchange_rate,
        amount_total_from_bills,
        amount_total_from_credits,
        -- Booleans
        -- Dates
        authorized_at,
        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ ref('int_vendor_payments') }}
)

select *
from final
