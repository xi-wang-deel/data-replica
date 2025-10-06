-- stg_deel_public__eor_employee_onboarding_flows.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as onboarding_id,
        eor_contract_id,
        parse_json(work_eligibility_data) as work_eligibility_data,
        parse_json(ea_signing_data) as ea_signing_data,
        parse_json(payroll_compliance_data) as payroll_compliance_data,
        parse_json(ea_additional_details_data) as ea_additional_details_data,
        parse_json(ea_auto_sendout_details) as ea_auto_sendout_details,
        parse_json(state_machine_instance) as state_machine_instance,
        xstate_template_id,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'eor_employee_onboarding_flows') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
