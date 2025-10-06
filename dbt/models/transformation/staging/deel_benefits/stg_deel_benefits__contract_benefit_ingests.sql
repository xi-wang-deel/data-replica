-- stg_deel_benefits__contract_benefit_ingests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_benefits',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as contract_benefit_ingest_id,
        ba_contract_benefit_id,
        user_id,
        benefit_id,
        contract_id,
        employee_selected_provider_id,
        employee_selected_plan_id,
        registration_number,
        organization_id,

        -- Strings
        enrollment_status,
        employee_selected_plan_name,
        employee_selected_provider_name,
        currency,
        update_type,

        -- Numerics
        final_client_contribution,
        final_employee_contribution,
        client_selection_monthly_cost,
        employee_selection_monthly_cost,
        number_of_dependents,

        -- Timestamps
        created_at::timestamp_tz as created_at

    from
        {{ source('deel_benefits_stream', 'contract_benefit_ingests') }}
    where "_meta/op" != 'd'
)

select *
from final
