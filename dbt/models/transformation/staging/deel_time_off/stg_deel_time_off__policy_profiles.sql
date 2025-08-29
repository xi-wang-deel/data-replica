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
        id::string as policy_profile_id,
        employment_id::string as time_off_employment_id,
        profile_id::string as time_off_profile_id,
        organization_id::string as organization_id,
        policy_id::string as policy_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_time_off_stream', 'policy_profiles') }}
    where "_meta/op" != 'd'
)

select *
from final
