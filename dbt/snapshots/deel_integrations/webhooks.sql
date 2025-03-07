{% snapshot deel_integrations__webhooks_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_oauth2',
    strategy = 'timestamp',
    unique_key = 'id',
    updated_at = 'updated_at',
    invalidate_hard_deletes = True,
  )
}}

select * from {{ source('deel_integrations', 'webhooks') }}

{% endsnapshot %}