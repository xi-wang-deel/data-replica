-- int_unreconciled_transactions_breakdown_snapshot

{% snapshot int_client_payment_statements_breakdown_snapshot %}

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
        payment_statement_id,
        payment_transactions_agg,
        is_ps_not_fully_reconciled,
        unallocated_amount_usd,
        payment_adjustment_amount_usd,
        payment_amount_due_usd,
        payment_amount_usd
    from {{ ref('int_client_payment_statements_breakdown') }}

{% endsnapshot %}
