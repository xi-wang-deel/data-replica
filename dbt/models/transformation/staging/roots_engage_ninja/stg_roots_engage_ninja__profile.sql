-- stg_roots_engage_ninja__profile.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_ninja',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_ninja_profile_id,
        user_id,
        uuid,
        roots_user_id,
        slack_user_id,
        company_id,
        location_id,
        custom_working_schedule_id,
        employment_status_id,
        department_id,
        reports_to_id,

        -- Strings
        first_name,
        last_name,
        personal_email,
        hris_id,
        local_timezone,
        job_title,
        country,

        -- Numerics

        -- Booleans
        authorized as is_authorized,

        -- Dates
        deactivated_on as deactivated_on_date,
        start_date,
        joined_on as joined_on_date,

        -- Timestamps
        created_at as engage_profile_created_at,
        _fivetran_synced
    from {{ source('engage_ninja', 'ninja_profile') }}
    where _fivetran_deleted = FALSE
)

select *
from final
