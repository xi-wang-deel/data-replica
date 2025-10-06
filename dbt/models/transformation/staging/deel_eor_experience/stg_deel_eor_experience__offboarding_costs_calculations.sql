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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from
        {{ source('deel_eor_experience_stream', 'offboarding_costs_calculations') }}
    where "_meta/op" != 'd'

)

select *
from final
