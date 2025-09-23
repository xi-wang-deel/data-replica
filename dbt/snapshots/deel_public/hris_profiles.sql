{% snapshot deel_public__hris_profiles_snapshot %}

{{
  config(
    tags = ['bi_daily'],
    target_schema = 'deel_public',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    {{ dbt_utils.star(source('deel_public_stream', 'hris_profiles'), except = ['created_at', 'updated_at']) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    null::number as zavvy_company_user_id,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at
from
    {{ source('deel_public_stream', 'hris_profiles') }}

{% endsnapshot %}
