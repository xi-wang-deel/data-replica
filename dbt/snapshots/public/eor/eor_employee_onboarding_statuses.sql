{% snapshot eor_employee_onboarding_statuses_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'status_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as status_id,
    country,
    friendly_name,
    updated_at::timestamp_tz as updated_at,
    parent_id,
    name,
    created_at::timestamp_tz as created_at,
    deleted_at::timestamp_tz as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'eor_employee_onboarding_statuses') }}

{% endsnapshot %}
