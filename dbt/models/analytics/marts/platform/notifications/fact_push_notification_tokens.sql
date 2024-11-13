-- fact_push_notification_tokens.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'platform',
    tags = ['hourly']
) }}

with final as (

    select
        unique_key,
        opt_in_event_id,
        user_id,
        push_notification_token_id,
        device_id,
        profile_id,
        notification_preference_id,
        organization_id,
        team_id,

        profile_type,
        opt_in_method,
        is_push_notification_enabled,
        notification_format,

        token_expiration_date,
        token_created_at,
        token_updated_at,
        preference_created_at,
        preference_updated_at

    from {{ ref('int_push_notification_tokens') }}

)

select *
from final
