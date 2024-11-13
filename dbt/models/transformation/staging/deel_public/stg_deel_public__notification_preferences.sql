-- stg_deel_public__notification_preferences.sql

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
        id as notification_preference_id,
        notification_group_id,
        profileid as profile_id,
        organization_id,
        teamid as team_id,

        -- Strings
        lower(notification_format) as notification_format,

        -- Booleans
        email_disabled as is_email_disabled,
        push_disabled as is_push_disabled,

        -- Timestamps
        createdat as preference_created_at,
        updatedat as preference_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'notification_preferences') }}
    where
        _fivetran_deleted = false
        and deletedat is null

)

select *
from final
