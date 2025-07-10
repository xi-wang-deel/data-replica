-- int_unreconciled_transactions_breakdown_snapshot

{% snapshot int_payment_transactions_breakdown_snapshot %}

{{ config(
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
    target_schema = 'fintech',
    tags = ['daily']
) }}

    select
        unique_key,
        organization_id,
        has_paygroup_tag,
        payment_transaction_id,
        invoices_in_payment_transaction,
        is_not_fully_allocated,
        transactions_amount_usd,
        amount_allocated_to_ps_usd,
        amount_allocated_to_balance_usd,
        amount_refunded_usd,
        not_fully_allocated_amount_to_ps_usd,
        not_fully_allocated_amount_usd,
        amount_to_be_allocated_usd,
        delta
    from {{ ref('int_payment_transactions_breakdown') }}

{% endsnapshot %}
