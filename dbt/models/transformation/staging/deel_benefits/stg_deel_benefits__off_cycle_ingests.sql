-- stg_deel_benefits__off_cycle_ingests

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as off_cycle_ingests_id,
        employee_selected_provider_name,
        benefit_id,
        contract_oid,

        -- Strings
        country_code,
        benefit_name,
        employee_selected_plan_name,
        payroll_month,
        status,
        enrollment_status,
        type,

        -- Numerics
        final_client_contribution,
        final_employee_contribution,

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_benefits', 'off_cycle_ingests') }}
    where
        _fivetran_deleted = false
)

select *
from final
