-- stg_deel_eor_experience__offboarding_costs_calculations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as offboarding_costs_calculation_id,
        requester_profile_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience', 'offboarding_costs_calculations') }}
    where _fivetran_deleted = false

)

select *
from final
