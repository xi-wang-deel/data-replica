{% snapshot eor_icps_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'icp_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as icp_id,
    internal as is_internal,
    is_affiliate,
    name,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'icps') }}

{% endsnapshot %}
