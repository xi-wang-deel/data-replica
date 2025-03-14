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
        work_eligibility_data,
        ea_signing_data,
        payroll_compliance_data,
        ea_additional_details_data,
        ea_auto_sendout_details,
        state_machine_instance,
        xstate_template_id,
        created_at,
        updated_at,
        deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'eor_employee_onboarding_flows') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
