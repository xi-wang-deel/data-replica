{% snapshot payroll_events_snapshot %}

{{ config(
    tags = ['hourly', 'admin_snapshot', 'snapshot'],
    target_schema = 'deel_employment',
    unique_key = 'payroll_event_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    id as payroll_event_id,
    payroll_settings_id,
    payroll_schedule_id,
    reference,
    "START" as start_at,
    lock,
    "END" as end_at,
    state,
    created_at,
    updated_at,
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_employment_stream', 'payroll_events') }}

{% endsnapshot %}
