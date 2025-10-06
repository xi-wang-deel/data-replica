{% snapshot deel_oauth2__webhooks_snapshot %}
-- Snapshot retained for reference; source table no longer updates, exclude from runs
{{
  config(
    target_schema = 'deel_oauth2',
    strategy = 'timestamp',
    unique_key = 'id',
    updated_at = 'updated_at',
    invalidate_hard_deletes = True,
  )
}}

select * from {{ source('oauth2_webhooks', 'webhooks') }}

{% endsnapshot %}