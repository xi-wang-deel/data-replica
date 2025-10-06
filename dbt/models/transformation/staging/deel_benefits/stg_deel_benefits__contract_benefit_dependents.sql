-- stg_deel_benefits__contract_benefit_dependents.sql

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
        id as ba_contract_benefit_dependent_id,
        dependent_id,
        contract_benefit_id as ba_contract_benefit_id,
        -- Strings
        -- Numerics
        try_to_number(assigned_value::varchar) as dependent_benefit_amount,
        -- Booleans
        -- Dates
        coverage_start_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        enrolled_date::timestamp_tz as enrolled_date
    -- Semi-structured data
    from
        {{ source('deel_benefits_stream', 'contract_benefit_dependents') }}
    where "_meta/op" != 'd'
)

select *
from final
