{% snapshot deel_public__hris_profiles_custom_fields_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

select
    {{ dbt_utils.star(source('deel_public_stream', 'hris_profiles_custom_fields')) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'hris_profiles_custom_fields') }}

{% endsnapshot %}
