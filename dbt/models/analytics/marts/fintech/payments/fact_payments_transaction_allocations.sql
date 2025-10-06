-- fact_payments_transaction_allocations

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        payments_transaction_allocations_id,
        payments_transaction_id,
        resource_type,
        invoice_id,
        invoice_ref,
        external_resource_id,
        -- Strings
        reason,
        note,
        -- Numerics
        amount,
        amount_allocated_to_ps,
        amount_allocated_to_ps_usd,
        amount_allocated_to_balance,
        amount_allocated_to_balance_usd,
        amount_refunded,
        amount_refunded_usd,
        count_invoices_allocated,

        -- Booleans
        is_automatically_reconciled,
        is_paygroup_invoice,

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ ref('int_payments_transaction_allocations') }}
)

select * from final
