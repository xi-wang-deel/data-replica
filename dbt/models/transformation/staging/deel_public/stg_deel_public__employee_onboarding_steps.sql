-- stg_deel_public__employee_onboarding_steps.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --ids
        id as employee_onboarding_step_id,
        global_payroll_details_id,
        contract_id,
        eor_contract_id,

        -- Strings
        name,
        lower(status) as status,

        -- Booleans
        required_for_payroll as is_required_for_payroll,
        required_for_employee_sign as is_required_for_employee_sign,

        --timestamps
        created_at,
        updated_at,
        deleted_at,
        started_at,
        ended_at,
        deadline,

        --semi structured data
        context

    from {{ source('deel_public', 'employee_onboarding_steps') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

