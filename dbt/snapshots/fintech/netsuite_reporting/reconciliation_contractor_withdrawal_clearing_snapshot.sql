-- reconciliation_contractor_withdrawal_clearing_snapshot

{% snapshot reconciliation_contractor_withdrawal_clearing_snapshot %} -- noqa

{{ config(
    target_schema = 'fintech',
    strategy = 'check',
    unique_key = 'unique_key',
    check_cols = 'all',
    tags = ['netsuite_accounts']
  )
}}

    select
        *
    from {{ ref('int_netsuite_reconciliation_contractor_withdrawal_clearing') }}

{% endsnapshot %}
