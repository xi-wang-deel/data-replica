{% snapshot deel_employment__payroll_settings_snapshot %}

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
    id,
    icp_id,
    experience_type,
    payroll_legal_entity_id,
    updated_at::timestamp_ntz as updated_at,
    created_at::timestamp_ntz as created_at,
    cycle_type,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced,
    is_active,
    embedded_payroll_enabled,
    is_soft_gp_enabled,
    parse_json(last_payroll_event::varchar) as last_payroll_event,
    deactivated_by,
    deactivated_at::timestamp_ntz as deactivated_at,
    legal_entity_internal_id,
    name,
    deactivation_reason,
    deactivation_subreason,
    deactivation_reason_additional_details,
    try_cast(payroll_submission_policy_id as integer) as payroll_submission_policy_id,
    cast(payroll_package_policy_id as string) as payroll_package_policy_id
from
    {{ source('deel_employment_stream', 'payroll_settings') }}

{% endsnapshot %}
