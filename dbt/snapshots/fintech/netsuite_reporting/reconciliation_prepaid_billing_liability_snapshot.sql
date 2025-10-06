-- reconciliation_prepaid_billing_liability_snapshot.sql

{% snapshot reconciliation_prepaid_billing_liability_snapshot %} -- noqa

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
    from {{ ref('int_netsuite_reconciliation_prepaid_billing_liability') }}

{% endsnapshot %}
