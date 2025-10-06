{% snapshot deel_employment__payroll_schedules_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- this snapshot is disabled

select
    {{ dbt_utils.star(source('deel_employment_stream', 'payroll_schedules'), except = ['updated_at', 'created_at']) }},
    null as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    updated_at::timestamp_ntz as updated_at,
    created_at::timestamp_ntz as created_at
from
    {{ source('deel_employment_stream', 'payroll_schedules') }}

{% endsnapshot %}
