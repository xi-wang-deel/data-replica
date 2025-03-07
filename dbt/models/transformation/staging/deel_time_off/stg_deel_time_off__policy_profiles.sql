-- stg_deel_time_off__policy_profiles

{{
  config(
    materialized = 'view',
    schema = 'deel_time_off',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as policy_profile_id,
        employment_id as time_off_employment_id,
        profile_id as time_off_profile_id,
        organization_id,
        policy_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_time_off', 'policy_profiles') }}
    where _fivetran_deleted = false
)

select *
from final
