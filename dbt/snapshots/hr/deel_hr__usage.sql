{% snapshot deel_hr__usage_snapshot %}

{{ config(
    tags = ['hourly', 'hr_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- deactivating this snapshot, it is not used. The source data is a snapshot

select {{ dbt_utils.star(source('deel_public_stream', 'hris_usage_snapshots')) }},
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
from {{ source('deel_public_stream', 'hris_usage_snapshots') }}

{% endsnapshot %}
