-- int_financial_account_locks_snapshot

{% snapshot int_financial_account_locks_snapshot %}

{{ config(
    unique_key = 'financial_account_lock_id',
    strategy = 'check',
    check_cols = 'all',
    target_schema = 'fintech',
    tags = ['hourly'],
    enabled = false
) }}

    select
        financial_account_lock_id,
        is_locked,
        last_lock_date

    from {{ ref('int_financial_account_locks') }}

{% endsnapshot %}
