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
    created_at,
    updated_at,
    null as deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_employment', 'employment_payroll_events') }}

{% endsnapshot %}
