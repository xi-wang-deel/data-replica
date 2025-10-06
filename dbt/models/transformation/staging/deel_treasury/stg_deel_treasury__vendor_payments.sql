-- stg_deel_treasury__vendor_payments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as vendor_payment_id,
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
        first_failed_at,
        _fivetran_synced
        -- Semi-structured data

    from
        {{ source('deel_treasury', 'vendor_payments') }}
    where not _fivetran_deleted
)

select *
from final
