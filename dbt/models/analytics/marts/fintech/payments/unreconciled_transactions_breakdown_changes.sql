-- unreconciled_transactions_breakdown_changes

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
) }}

with final as (
    select
        unique_key,
        organization_id,
        date,
        has_paygroup_tag,
        n_transactions,
        transactions_amount_usd,
        amount_allocated_to_ps_usd,
        amount_allocated_to_balance_usd,
        amount_refunded_usd,
        not_fully_allocated_amount_to_ps_usd,
        not_fully_allocated_amount_usd,
        not_fully_allocated_transactions,
        amount_to_be_allocated_usd,
        payment_transaction_delta,
        payment_transaction_delta_perc_over_total_transactions_amount,
        not_fully_reconciled_payment_statements,
        unallocated_amount_usd,
        payment_adjustment_amount_usd,
        payment_amount_due_usd,
        payment_amount_usd,
        delta,
        delta_perc_over_payment_due_amount

    from {{ ref('int_unreconciled_transactions_breakdown_changes') }}
)

select *
from final
