{% snapshot tags_snapshot %}

{{ config(
    tags = ['hourly', 'tags_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id,
    updated_at,
    name,
    description,
    created_at,
    cast(null as timestamptz) as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'tags') }}

{% endsnapshot %}
