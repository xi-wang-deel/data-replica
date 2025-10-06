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
        createdat::timestamp_tz as preference_created_at,
        updatedat::timestamp_tz as preference_updated_at,
        _record_merged_at::timestamp_tz as fivetran_synced_at

    from {{ source('deel_public_stream', 'notification_preferences') }}
    where
        "_meta/op" != 'd'
        and deletedat is null

)

select *
from final
