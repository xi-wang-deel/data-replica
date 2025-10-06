-- stg_roots_engage_ninja__user.sql

{{ config(
    materialized = 'view',
    schema = 'roots_engage_ninja',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id as engage_ninja_user_id,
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

        -- Timestamps
        last_login,
        created_at,
        _fivetran_synced

    from {{ source('engage_ninja', 'ninja_user') }}
    where _fivetran_deleted = FALSE
)

select *
from final
