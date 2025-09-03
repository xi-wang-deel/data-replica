-- stg_slack_deel_external_cs_channels__users

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as slack_cs_user_id,
        team_id as slack_cs_user_team_id,
        color as slack_cs_user_theme_color_id,
        "profile/avatar_hash" as slack_cs_user_profile_avatar_hash,

        -- Strings
        real_name as slack_cs_user_real_name,
        name as slack_cs_user_name,
        tz as slack_cs_user_timezone,
        tz_label as slack_cs_user_timezone_label,
        "profile/status_emoji" as slack_cs_user_profile_status_emoji,
        "profile/status_text" as slack_cs_user_profile_status_text,
        "profile/display_name" as slack_cs_user_profile_display_name,
        "profile/display_name_normalized" as slack_cs_user_profile_display_name_normalized,
        "profile/real_name" as slack_cs_user_profile_real_name,
        "profile/real_name_normalized" as slack_cs_user_profile_real_name_normalized,
        "profile/title" as slack_cs_user_profile_title,
        "profile/last_name" as slack_cs_user_profile_last_name,
        "profile/first_name" as slack_cs_user_profile_first_name,
        "profile/team" as slack_cs_user_profile_team,
        "profile/skype" as slack_cs_user_profile_skype,
        "profile/phone" as slack_cs_user_profile_phone,
        "profile/email" as slack_cs_user_profile_email,
        "profile/image_original" as slack_cs_user_profile_image_original,
        "profile/image_24" as slack_cs_user_profile_image_24,
        "profile/image_32" as slack_cs_user_profile_image_32,
        "profile/image_48" as slack_cs_user_profile_image_48,
        "profile/image_72" as slack_cs_user_profile_image_72,
        "profile/image_192" as slack_cs_user_profile_image_192,
        "profile/image_512" as slack_cs_user_profile_image_512,
        "profile/image_1024" as slack_cs_user_profile_image_1024,

        -- Numerics
        round(tz_offset / 3600.0, 2) as utc_offset_hours,

        -- Booleans
        is_admin as slack_cs_user_is_admin,
        has_2fa as slack_cs_user_has_2fa,
        is_owner as slack_cs_user_is_owner,
        is_primary_owner as slack_cs_user_is_primary_owner,
        is_restricted as slack_cs_user_is_restricted,
        is_ultra_restricted as slack_cs_user_is_ultra_restricted,
        is_bot as slack_cs_user_is_bot,
        is_app_user as slack_cs_user_is_app_user,
        deleted as slack_cs_user_is_deleted,

        -- Timestamps
        to_timestamp(flow_published_at) as slack_cs_user_published_at,
        to_timestamp(updated) as slack_cs_user_updated_at,

        -- JSON
        flow_document as slack_cs_user_flow_document

    from
        {{ source('slack_deel_external_stream', 'users') }}
)

select *
from final
