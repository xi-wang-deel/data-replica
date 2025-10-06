-- stg_sorted_public__auth_user.sql

{{
  config(
    materialized = 'view',
    schema = 'sorted_public',
    tags = ['sorted', 'hourly']
  )
}}

with final as (
    select

        -- IDs
        au.id as auth_user_id,
        au.deel_profile_id,

        -- Strings
        au.last_name,
        -- au.password,
        au.deel_profile_type,
        au.first_name,
        au.email,
        au.username,

        -- Numerics

        -- Booleans
        au.is_superuser,
        au.is_active,
        au.is_staff,

        -- Dates

        -- Timestamps
        au.last_login,
        au.date_joined

        -- Semi-structured data


    from {{ source('sorted_public', 'auth_user') }} as au
)

select *
from final
