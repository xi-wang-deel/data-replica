-- stg_roots_engage_org__user.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_org',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_org_user_id,
        uuid,

        -- Strings
        first_name,
        last_name,
        org_email,
        email,
        username,

        -- Numerics

        -- Booleans
        is_active,
        is_superuser,
        is_staff,

        -- Dates
        date_joined,

        -- Timestamps
        last_login,
        created_at,
        _fivetran_synced

    from {{ source('engage_org', 'org_user') }}
    where _fivetran_deleted = false
)

select *
from final

