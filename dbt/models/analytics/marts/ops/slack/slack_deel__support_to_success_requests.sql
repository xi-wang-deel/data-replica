-- slack_deel__support_to_success_requests.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        channel_message_id,


        -- Strings
        requester,
        request_type,
        client_profile_link,
        client_organization_link,
        employee_ic_profile_link,
        zendesk_link,
        customer_success_owner_manager,
        account_owner,
        details_of_pending_info_or_issue,
        requested_next_steps,
        username,
        emoji_reactions,

        -- Numerics


        -- Booleans


        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- JSON

    from {{ ref('int_slack_deel__support_to_success_requests') }}
)

select *
from final
