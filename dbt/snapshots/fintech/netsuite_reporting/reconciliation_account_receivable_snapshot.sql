-- reconciliation_account_receivable_snapshot

{% snapshot reconciliation_account_receivable_snapshot %} -- noqa

{{ config(
    target_schema = 'fintech',
    strategy = 'check',
    unique_key = 'unique_key',
    snowflake_warehouse = 'TRANSFORMING_S',
    check_cols = 'all',
    tags = ['netsuite_accounts']
  )
}}

    select
        *
    from {{ ref('int_netsuite_reconciliation_account_receivable') }}

{% endsnapshot %}
