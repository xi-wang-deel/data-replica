-- stg_deel_public_stream__employee_onboarding_steps_live

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source']
  )
}}

with final as (
    select
        -- Primary Key
        id as employee_onboarding_step_id,

        -- IDs
        contract_id,
        eor_contract_id,

        -- Strings
        name,
        status,
        "_meta/op" as meta_op,

        -- Numerics

        -- Booleans
        required_for_payroll,
        display_for_employee,
        required_for_employee_sign,
        display_for_client,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        context,

        -- Other
        updated_at,
        ended_at,
        deleted_at,
        deadline,
        created_at,
        flow_published_at,
        started_at

    from {{ source('deel_public_stream', 'employee_onboarding_steps_live') }}
    where "_meta/op" != 'd'
)

select *
from final
