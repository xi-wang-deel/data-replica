{% snapshot eor_employee_onboarding_flows_snapshot %}

{{ config(
    tags = ['bi_daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'onboarding_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as onboarding_id,
    eor_contract_id,
    work_eligibility_data,
    ea_signing_data,
    payroll_compliance_data,
    ea_additional_details_data,
    state_machine_instance,
    xstate_template_id,
    created_at::timestamp_tz as created_at,
    updated_at::timestamp_tz as updated_at,
    deleted_at::timestamp_tz as deleted_at,
    "_meta/op" = 'd' as _fivetran_deleted,
    _record_merged_at::timestamp_tz as _fivetran_synced
from
    {{ source('deel_public_stream', 'eor_employee_onboarding_flows') }}

{% endsnapshot %}
