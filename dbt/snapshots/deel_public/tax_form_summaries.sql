{% snapshot deel_public__tax_form_summaries_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false,
  )
}}

-- this snapshot is disabled.

select
    {{ dbt_utils.star(source('deel_public_stream', 'tax_form_summaries')) }},
    null as deleted_at,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    "_meta/op" = 'd' as _fivetran_deleted
from
    {{ source('deel_public_stream', 'tax_form_summaries') }}
where "_meta/op" != 'd'
{% endsnapshot %}
