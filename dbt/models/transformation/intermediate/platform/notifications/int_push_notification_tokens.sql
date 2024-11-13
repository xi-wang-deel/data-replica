-- int_push_notification_tokens.sql

{{
  config(
    materialized = 'table',
    schema = 'platform',
    tags = ['hourly']
  )
}}

with tokens as ( -- active tokens

    select
        push_notification_token_id,
        user_id,
        device_id,
        token_expiration_date,
        token_created_at,
        token_updated_at
    from {{ ref('stg_deel_public__push_notification_tokens') }}
    where token_expiration_date::date > current_date

),

preferences as (

    select
        notification_preference_id,
        profile_id,
        organization_id,
        team_id,
        is_push_disabled,
        notification_format,
        preference_created_at,
        preference_updated_at
    from {{ ref('stg_deel_public__notification_preferences') }}
    where notification_group_id = 5 -- only supported notification group

),

profiles as (

    select
        profile_id,
        user_id,
        profile_type,
        last_email_login_at
    from {{ ref('int_profile') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['tokens.push_notification_token_id', 'profiles.profile_id', 'preferences.notification_preference_id']) }}
            as unique_key,
        {{ dbt_utils.generate_surrogate_key(['profiles.profile_id', 'tokens.device_id']) }} as opt_in_event_id,
        tokens.user_id,
        tokens.push_notification_token_id,
        tokens.device_id,

        -- profile-related IDs
        profiles.profile_id,
        preferences.notification_preference_id,
        preferences.organization_id,
        preferences.team_id,

        profiles.profile_type,

        -- derived columns
        case
            when preferences.is_push_disabled is null then true  -- no preference record, opted in by default
            when preferences.is_push_disabled = false then true  -- preference exists, and push is enabled
            else false                                           -- preference exists, and push is disabled
        end as is_push_notification_enabled,
        case
            when preferences.is_push_disabled is null then 'device'       -- opted in by device (no preference)
            when preferences.is_push_disabled = false then 'app_settings' -- opted in by app settings
            else 'app_settings'                                           -- not opted in (explicitly disabled in app settings)
        end as opt_in_method,

        preferences.notification_format,

        -- token-related timestamps
        tokens.token_expiration_date,
        tokens.token_created_at,
        tokens.token_updated_at,

        -- preference-related timestamps
        preferences.preference_created_at,
        preferences.preference_updated_at

    from tokens
        inner join profiles on tokens.user_id = profiles.user_id
        left join preferences on profiles.profile_id = preferences.profile_id

)

select *
from final
