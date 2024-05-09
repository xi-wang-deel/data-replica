-- stg_deel_public__ba_contract_benefit_dependents.sql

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
        id as ba_contract_benefit_dependent_id,
        dependent_id,
        contract_benefit_id as ba_contract_benefit_id,
        -- Strings
        -- Numerics
        assigned_value as dependent_benefit_amount,
        -- Booleans
        -- Dates
        coverage_start_date,

        -- Timestamps
        created_at,
        updated_at,
        enrolled_date
    -- Semi-structured data
    from
        {{ source('deel_public', 'ba_contract_benefit_dependents') }}
    where _fivetran_deleted = false
)

select *
from final
