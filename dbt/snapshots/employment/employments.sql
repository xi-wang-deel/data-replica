{% snapshot employments_snapshot %}

{{ config(
    tags = ['hourly', 'admin_snapshot', 'snapshot'],
    target_schema = 'deel_employment',
    unique_key = 'employment_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

select
    id as employment_id,
    client_team_id,
    eor_contract_id,
    icp_id,
    payroll_legal_entity_id,
    employee_id,
    status,
    country,
    created_at,
    updated_at,
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_employment_stream', 'employments') }}

{% endsnapshot %}
