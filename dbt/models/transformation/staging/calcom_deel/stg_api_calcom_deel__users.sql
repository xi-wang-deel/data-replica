-- stg_api_calcom_deel__users.sql

{{
  config(
    materialized = 'view',
    schema = 'calcom',
    unique_key = 'calcom_user_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as calcom_user_id,
        defaultscheduleid as default_schedule_id,

        -- Strings
        username,
        name as full_name,
        email as email,
        bio,
        avatarurl as avatar_url,
        timezone as user_timezone,
        weekstart as week_start,
        apptheme as app_theme,
        theme,
        locale as user_locale,
        brandcolor as brand_color,
        darkbrandcolor as dark_brand_color,
        _audit_created_by as created_by_user,

        --Numerics
        timeformat as time_format,
        invitedto as invited_to,

        --Booleans
        hidebranding as is_branding_hidden,
        allowdynamicbooking as is_dynamic_booking_allowed,
        verified as is_user_verified,

        -- Dates
        createddate as user_created_date,

        -- Timestamps
        emailverified as email_verified_at,
        _audit_created_date as audit_created_at

    from {{ source('api', 'cal_users') }}
    --API Airflow ingest generates duplicates on each run
    qualify row_number() over (partition by calcom_user_id order by audit_created_at desc) = 1
)

select *
from final
