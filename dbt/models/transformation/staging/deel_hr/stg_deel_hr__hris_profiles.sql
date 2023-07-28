-- stg_deel_hr__hris_profiles.sql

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
        id as hris_profile_id,
        oid,
        user_id,
        organization_id,
        slack_user_id,
        address_id,
        worker_id,

        -- Strings
        country,
        state,
        work_email,
        email,
        first_name,
        middle_name,
        last_name,
        nationality,



        -- Numerics

        -- Booleans

        -- Dates
        start_date,
        date_of_birth,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'hris_profiles') }}
    where _fivetran_deleted = false
)

select *
from final
