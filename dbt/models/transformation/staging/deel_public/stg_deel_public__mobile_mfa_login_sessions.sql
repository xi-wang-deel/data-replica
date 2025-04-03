-- stg_deel_public__mobile_mfa_login_sessions

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        request_id,
        profile_id,
        id as mobile_mfa_login_sesssion_id,
        user_id,

        -- Strings
        browser_name,
        country,
        device_model,
        status,
        city,
        profile_country,
        email,

        -- Numerics
        latitude,
        longitude,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at,
        expires_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'mobile_mfa_login_sessions') }}
    where _fivetran_deleted = false
)

select *
from final
