-- invoice_payments_allocation

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with final as (
    select
        unique_key,
        -- IDs
        payments_transaction_allocations_id,
        payments_transaction_id,
        invoice_id,
        organization_id,
        financial_transaction_id,
        reconciliation_id,
        deel_platform_id,
        financial_account_id,
        netsuite_journal_entry_id,
        -- Strings
        resource_type,
        ipt_join_type,
        status,
        payment_transaction_type,
        deel_platform_type,
        tms_provider,
        financial_account_name,
        financial_account_currency,
        direction,
        allocation_status,
        -- Numerics
        allocated_to_balance,
        refunded_amount,
        allocated_amount,
        allocated_amount_usd,
        total_allocated_to_invoices_amount,
        reserved_funds_for_invoice,
        tms_amount,
        tms_fee,
        tms_usd_amount,
        tms_usd_fee,
        total_allocated_amount,
        to_be_allocated_amount,
        -- Booleans
        is_duplicated_ipt,
        is_financial_transaction_duplicated,
        is_automatically_reconciled,
        -- Dates
        -- Timestamps
        created_at,
        tms_created_at,
        tms_reconciled_at

        -- Semi-structured data
    from {{ ref('int_invoice_payments_allocation') }}
)

select * from final
