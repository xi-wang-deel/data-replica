-- eor_template_redline_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'redline_request_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,
        template_redline_request_id,
        creator_profile_id,
        creator_organization_id,
        jira_issue_key,
        template_redline_request_item_id,
        template_redline_request_item_settings_id,

        -- Strings
        template_redline_request_status,
        template_redline_request_item_status,
        current_step,
        redline_request_type,
        redline_request_reason_type,
        custom_redline_request_reason_type,
        creator_email,
        creator_name,

        -- Numerics
        -- Booleans
        is_completed,
        is_advanced,
        is_enabled,
        -- Dates
        -- Timestamps
        created_at,
        resolution_at,
        cancellation_at,
        updated_at
        -- Semi-structured data
    from
        {{ ref('int_eor_template_redline_requests') }}
)

select *
from final
