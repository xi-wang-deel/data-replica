-- stg_deel_public__admin_profile.sql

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
        id as admin_profile_id,
        user_id,

        -- Strings
        first_name as admin_profile_first_name,
        last_name as admin_profile_last_name,
        coalesce(name, first_name || ' ' || last_name) as admin_profile_full_name,
        email as admin_profile_email,
        pic_url,
        phone as admin_profile_phone,
        cal_com_link,

        -- Numerics
        -- Booleans
        is_active as is_admin_profile_active,

        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_public', 'admin_profile') }}
    where _fivetran_deleted = false
)

select *
from final
