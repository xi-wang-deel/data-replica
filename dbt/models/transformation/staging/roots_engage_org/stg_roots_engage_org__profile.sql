-- stg_roots_engage_org__profile.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_org',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        uuid as engage_org_profile_id,
        user_id,
        uuid,
        roots_user_id,
        slack_user_id,
        company_id,
        location_id,
        department_id,
        reports_to_id,
        external_id,

        -- Strings
        first_name,
        last_name,
        local_timezone,
        job_title,

        -- Numerics

        -- Booleans
        is_admin,
        authorized as is_authorized,
        is_roots_admin,

        -- Dates
        start_date,

        -- Timestamps
        initially_authorized_at,
        created_at,
        _fivetran_synced

    from {{ source('engage_org', 'org_profile') }}
    where _fivetran_deleted = false
)

select *
from final
