{% snapshot deel_employment__employment_payroll_events_snapshot %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'deel_employment',
    unique_key = 'id',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    enabled = true
  )
}}

select
    {{ dbt_utils.star(source('deel_employment_stream', 'employment_payroll_events'), except = ['updated_at', 'created_at']) }},
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    created_at::timestamp_ntz as created_at,
    updated_at::timestamp_ntz as updated_at
from
    {{ source('deel_employment_stream', 'employment_payroll_events') }}

{% endsnapshot %}
