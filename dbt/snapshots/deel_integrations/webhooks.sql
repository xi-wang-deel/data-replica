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

select *,
       _record_merged_at::timestamp_tz as _fivetran_synced,
       "_meta/op" = 'd' as _fivetran_deleted
 from {{ source('deel_integrations_stream', 'webhooks') }}

{% endsnapshot %}