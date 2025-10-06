{% snapshot deel_integrations__raw_events_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'deel_integrations',
    strategy = 'timestamp',
    unique_key = 'id',
    updated_at = 'updated_at',
    invalidate_hard_deletes = True,
  )
}}

    select * from {{ source('deel_integrations_stream', 'raw_events') }}

{% endsnapshot %}
