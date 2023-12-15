-- stg_deel_public__termination_reasons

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
        id as termination_reason_id,

        -- Strings
        name as termination_reason,
        type as termination_type,
        frequency,

        -- Numerics

        -- Booleans
        case
            when termination_reason = 'Contractor is moving to EOR contract with another provider' then true
            when termination_reason = 'Dissatisfied with Deel Customer Service' then true
            when termination_reason = 'Dissatisfied with Deel Pricing' then true
            when termination_reason = 'Dissatisfied with Deel Product' then true
            when termination_reason = 'No longer wish to work with Deel' then true
            when termination_reason = 'Moving to another country' then true
            when termination_reason = 'Contractor is moving to another country' then true
            when termination_reason = 'Contractor is moving to an employee' then true
            when termination_reason = 'Not happy with Deel' then true
            else false
        end as is_addressable
        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('deel_public', 'termination_reasons') }}
    where _fivetran_deleted = false
)

select *
from final
