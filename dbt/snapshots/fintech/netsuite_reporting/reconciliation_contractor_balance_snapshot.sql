-- reconciliation_contractor_balance_snapshot

{% snapshot reconciliation_contractor_balance_snapshot %} -- noqa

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
    from {{ ref('int_netsuite_reconciliation_contractor_balance') }}

{% endsnapshot %}
