{% snapshot employment_payroll_events_snapshot %}

{{ config(
    tags = ['hourly', 'admin_snapshot', 'snapshot'],
    target_schema = 'deel_employment',
    unique_key = 'employment_payroll_event_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    id as employment_payroll_event_id,
    employment_id,	
    payroll_event_id,
    created_by,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    created_at::timestamp_ntz as created_at,
    updated_at::timestamp_ntz as updated_at
    null as deleted_at
from
    {{ source('deel_employment_stream', 'employment_payroll_events') }}

{% endsnapshot %}
