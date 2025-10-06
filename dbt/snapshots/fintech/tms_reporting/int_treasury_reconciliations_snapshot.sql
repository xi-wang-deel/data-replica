-- int_treasury_reconciliations_snapshot

{% snapshot int_treasury_reconciliations_snapshot %}

{{ config(
    target_schema = 'fintech',
    strategy = 'check',
    unique_key = 'reconciliation_id',
    check_cols = 'all',
    tags = ['hourly']
) }}

    select
        reconciliation_id,
        type,
        deel_platform_id,
        sender_id,
        receiver_id,
        deel_platform_type,
        updated_at,
    from {{ ref('int_treasury_reconciliations') }}

{% endsnapshot %}