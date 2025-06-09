-- eor_redline_requests.sql

{{
  config(
    materialized = 'view',
    unique_key = 'redline_request_item_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly']
  )
}}

with final as (

    select

        -- Primary Key
        unique_key,

        -- IDs
        redline_request_id,
        eor_contract_id,
        creator_profile_id,
        jira_issue_id,
        redline_request_item_id,
        redline_request_item_settings_id,

        -- Strings
        redline_request_status,
        redline_request_item_status,
        redline_request_status_on_admin_platform,
        current_step,
        redline_request_type,
        redline_request_reason_type,
        custom_redline_request_reason_type,
        redline_request_consolidated_type,

        -- Numerics
        -- Booleans
        is_confirmed_completed,
        is_applied_to_all_eor_employees,
        is_advanced,
        is_enabled,
        -- Dates
        -- Timestamps
        created_at,
        resolution_at,
        cancellation_at,
        updated_at
        -- Semi-structured data

    from {{ ref('int_eor_redline_requests') }}
)

select *
from final
