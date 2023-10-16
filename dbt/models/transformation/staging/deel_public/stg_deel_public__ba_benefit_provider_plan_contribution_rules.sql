-- stg_deel_public__ba_benefit_provider_plan_contribution_rules.sql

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
        id as ba_benefit_provider_plan_contribution_rule_id,
        benefit_provider_plan_id,
        -- Strings
        coverage_group,
        employee_contribution_type,
        dependent_contribution_type,
        -- Numerics
        employee_contribution_value,
        dependent_contribution_value,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from {{ source('deel_public', 'ba_benefit_provider_plan_contribution_rules') }}
    where _fivetran_deleted = false
)

select *
from final
