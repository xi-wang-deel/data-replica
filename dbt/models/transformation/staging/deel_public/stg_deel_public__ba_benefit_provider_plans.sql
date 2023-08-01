-- stg_deel_public__ba_benefit_provider_plans.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as ba_benefit_provider_plan_id,
        ba_benefit_provider_id,
        -- Strings
        name,
        policy_number,
        description,
        -- Numerics
        employee_contribution_value,
        employee_max_contribution,
        employee_min_contribution,
        client_contribution_value,
        client_min_contribution,
        client_max_contribution,
        price_period,
        employee_contribution_type,
        client_contribution_type,
        -- Booleans
        allows_dependents as does_allow_dependents,
        is_hsa_compatible,
        -- Dates
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        provider_information
    from {{ source('deel_public', 'ba_benefit_provider_plans') }}
    where _fivetran_deleted = false
)

select *
from final
