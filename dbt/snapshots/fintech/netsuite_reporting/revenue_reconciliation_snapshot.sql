-- revenue_reconciliation_snapshot

{% snapshot revenue_reconciliation_snapshot %} -- noqa

{{ config(
    target_schema = 'fintech',
    strategy = 'check',
    unique_key = 'primary_key',
    check_cols = 'all',
    tags = ['netsuite_accounts']
  )
}}

    select
        *
    from {{ ref('rpt_revenue_reconciliation') }}

{% endsnapshot %}
