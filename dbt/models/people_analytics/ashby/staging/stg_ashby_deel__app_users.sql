-- stg_ashby_deel__app_users.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people','ashby']
  )
}}


with final as (
    select
        -- IDs
        app_user_id,
        organization_id,
        auth_provider_user_id,
        calendar_id,
        selected_home_dashboard_id,
        avatar_file_id,
        imported_id,
        gem_id,
        agency_id,

        -- Strings
        first_name,
        last_name,
        email,
        timezone,
        global_role,
        avatar_url,
        auth_provider,
        api_key_hash,
        alternate_slack_auth_email,
        auth_provider_avatar_version,
        timezone_source,

        -- Booleans
        is_service_user,
        app_user_enabled as is_app_user_enabled,
        initialized as is_initialized,
        use_tracking_links_in_sent_emails as is_tracking_links_enabled_in_sent_emails,
        allow_email_sync as is_email_sync_allowed,
        use_open_tracking_in_sent_emails as is_open_tracking_enabled_in_sent_emails,
        use_email_signatures_in_new_emails as is_email_signature_used_in_new_emails,
        insert_email_signature_before_quoted_content as is_email_signature_inserted_before_quoted_content,

        -- Timestamps
        app_user_created_at,
        app_user_updated_at,
        last_login as last_login_at,


        -- semi-structured
        report_home_tabs

    from
        {{ source('shares', 'app_user') }}
)

select *
from final
