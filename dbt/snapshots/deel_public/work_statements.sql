{% snapshot deel_public__work_statements_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all'
  )
}}


select
    {{ dbt_utils.star(source('deel_public_stream', 'workstatements')) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'workstatements') }}

{% endsnapshot %}
