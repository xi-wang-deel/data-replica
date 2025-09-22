{% snapshot deel_integrations__integration_transactions_snapshot %}
-- rows never update, only new ids or deletes need tracking
{{
  config(
    tags = ['daily'],
    target_schema = 'deel_integrations',
    strategy = 'check',
    unique_key = 'id',
    check_cols = ['id'],
    invalidate_hard_deletes = True,
  )
}}

    select * from {{ source('deel_integrations_stream', 'integration_transactions') }}

{% endsnapshot %}
