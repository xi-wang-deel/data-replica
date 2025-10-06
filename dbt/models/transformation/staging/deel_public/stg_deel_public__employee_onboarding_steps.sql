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
        null as global_payroll_details_id,
        contract_id,
        eor_contract_id,

        -- Strings
        name,
        lower(status) as status,

        -- Booleans
        required_for_payroll as is_required_for_payroll,
        required_for_employee_sign as is_required_for_employee_sign,

        --timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        deleted_at::timestamp_tz as deleted_at,
        started_at::timestamp_tz as started_at,
        ended_at::timestamp_tz as ended_at,
        deadline::timestamp_tz as deadline,

        --semi structured data
        parse_json(context) as context

    from {{ source('deel_public_stream', 'employee_onboarding_steps') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final

